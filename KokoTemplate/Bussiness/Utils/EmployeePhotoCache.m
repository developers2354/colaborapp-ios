//
//  EmployeePhotoCache.m
//  KokoTemplate
//

#import "EmployeePhotoCache.h"
#import "ManagerHolidaysWS.h"

static NSString * const kCacheFolderName    = @"EmployeePhotos";
static const NSTimeInterval kDiskTTLSeconds = 60 * 60 * 24; // 24h
static const NSUInteger kMemoryCountLimit   = 300;
static const NSUInteger kMemoryCostLimit    = 100 * 1024 * 1024; // ~100 MB

@interface EmployeePhotoCache ()
@property (nonatomic, strong) NSCache<NSString *, UIImage *> *memoryCache;
@property (nonatomic, copy)   NSString *diskFolderPath;
@property (nonatomic, strong) dispatch_queue_t readQueue;
@property (nonatomic, strong) dispatch_queue_t writeQueue;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableArray *> *pendingCompletions;
@property (nonatomic, strong) dispatch_queue_t pendingQueue;
@end

@implementation EmployeePhotoCache

#pragma mark - Lifecycle

+ (instancetype)sharedCache {
    static EmployeePhotoCache *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    if (self = [super init]) {
        _memoryCache = [[NSCache alloc] init];
        _memoryCache.name = @"com.coppel.colaborapp.employeePhotos";
        _memoryCache.countLimit = kMemoryCountLimit;
        _memoryCache.totalCostLimit = kMemoryCostLimit;

        _readQueue     = dispatch_queue_create("com.coppel.colaborapp.employeePhotos.read",
                                               dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_CONCURRENT, QOS_CLASS_USER_INITIATED, 0));
        _writeQueue    = dispatch_queue_create("com.coppel.colaborapp.employeePhotos.write",
                                               dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_UTILITY, 0));
        _pendingQueue  = dispatch_queue_create("com.coppel.colaborapp.employeePhotos.pending", DISPATCH_QUEUE_SERIAL);
        _pendingCompletions = [NSMutableDictionary dictionary];

        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
        _diskFolderPath = [paths.firstObject stringByAppendingPathComponent:kCacheFolderName];
        NSFileManager *fm = [NSFileManager defaultManager];
        if (![fm fileExistsAtPath:_diskFolderPath]) {
            [fm createDirectoryAtPath:_diskFolderPath
          withIntermediateDirectories:YES
                           attributes:nil
                                error:nil];
        }

        dispatch_async(_writeQueue, ^{ [self purgeExpiredDiskEntries]; });

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleMemoryWarning)
                                                     name:UIApplicationDidReceiveMemoryWarningNotification
                                                   object:nil];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - API pública

- (UIImage *)cachedImageForPersonId:(NSString *)personId {
    if (personId.length == 0) return nil;
    UIImage *mem = [self.memoryCache objectForKey:personId];
    if (mem) return mem;
    // Fallback síncrono a disco. Es costoso (~5 ms cuando hay hit en disco) pero
    // evita pegarle al WS si la foto ya está guardada en sesiones anteriores.
    UIImage *disk = [self loadFromDiskForPersonId:personId];
    if (disk) {
        [self.memoryCache setObject:disk
                             forKey:personId
                               cost:[self approximateCostForImage:disk]];
    }
    return disk;
}

- (void)imageForPersonId:(NSString *)personId
              completion:(void(^)(UIImage * _Nullable))completion {
    if (personId.length == 0) {
        if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion(nil); });
        return;
    }

    UIImage *cached = [self.memoryCache objectForKey:personId];
    if (cached) {
        if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion(cached); });
        return;
    }

    __block BOOL shouldFetch = NO;
    dispatch_sync(self.pendingQueue, ^{
        NSMutableArray *queue = self.pendingCompletions[personId];
        if (!queue) {
            queue = [NSMutableArray array];
            self.pendingCompletions[personId] = queue;
            shouldFetch = YES;
        }
        if (completion) [queue addObject:[completion copy]];
    });
    if (!shouldFetch) return;

    dispatch_async(self.readQueue, ^{
        UIImage *diskImage = [self loadFromDiskForPersonId:personId];
        if (diskImage) {
            [self.memoryCache setObject:diskImage
                                 forKey:personId
                                   cost:[self approximateCostForImage:diskImage]];
            [self deliverImage:diskImage forPersonId:personId];
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [ManagerHolidaysWS getEmployeePhotoWithPersonId:personId successBlock:^(id data) {
                NSString *photo = nil;
                @try {
                    id dataObj     = [data isKindOfClass:[NSDictionary class]] ? data[@"data"] : nil;
                    id responseObj = [dataObj isKindOfClass:[NSDictionary class]] ? dataObj[@"response"] : nil;
                    id raw         = [responseObj isKindOfClass:[NSDictionary class]] ? responseObj[@"photo"] : nil;
                    if ([raw isKindOfClass:[NSString class]]) photo = raw;
                } @catch (NSException *ignored) {}
                [self handleFetchedBase64:photo forPersonId:personId];
            } errorBlock:^(id error) {
                [self handleFetchedBase64:nil forPersonId:personId];
            }];
        });
    });
}

- (void)storeBase64:(NSString *)base64 forPersonId:(NSString *)personId {
    if (personId.length == 0) return;
    NSString *normalized = [self normalizeBase64:base64];
    if (normalized.length == 0) return;
    UIImage *image = [self decodeImageFromBase64:normalized];
    if (!image) return;
    [self.memoryCache setObject:image forKey:personId cost:[self approximateCostForImage:image]];
    dispatch_async(self.writeQueue, ^{
        [self saveImageToDisk:image forPersonId:personId];
    });
}

- (void)clearMemory {
    [self.memoryCache removeAllObjects];
}

- (void)clearAll {
    [self clearMemory];
    dispatch_async(self.writeQueue, ^{
        NSFileManager *fm = [NSFileManager defaultManager];
        [fm removeItemAtPath:self.diskFolderPath error:nil];
        [fm createDirectoryAtPath:self.diskFolderPath
      withIntermediateDirectories:YES
                       attributes:nil
                            error:nil];
    });
}

#pragma mark - Internos

- (void)handleMemoryWarning {
    [self clearMemory];
}

- (void)handleFetchedBase64:(NSString *)base64 forPersonId:(NSString *)personId {
    NSString *normalized = [self normalizeBase64:base64];
    UIImage *image = normalized.length > 0 ? [self decodeImageFromBase64:normalized] : nil;
    if (image) {
        [self.memoryCache setObject:image forKey:personId cost:[self approximateCostForImage:image]];
        dispatch_async(self.writeQueue, ^{
            [self saveImageToDisk:image forPersonId:personId];
        });
    }
    [self deliverImage:image forPersonId:personId];
}

- (void)deliverImage:(UIImage *)image forPersonId:(NSString *)personId {
    __block NSArray *blocks = nil;
    dispatch_sync(self.pendingQueue, ^{
        blocks = [self.pendingCompletions[personId] copy];
        [self.pendingCompletions removeObjectForKey:personId];
    });
    if (blocks.count == 0) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        for (void(^block)(UIImage * _Nullable) in blocks) {
            block(image);
        }
    });
}

- (NSString *)normalizeBase64:(NSString *)photo {
    if (!photo || photo.length == 0) return nil;
    NSString *result = [photo stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSRange comma = [result rangeOfString:@","];
    if (comma.location != NSNotFound && comma.location < result.length - 1) {
        result = [result substringFromIndex:comma.location + 1];
    }
    result = [result stringByReplacingOccurrencesOfString:@" "  withString:@""];
    result = [result stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    result = [result stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    if ([result hasPrefix:@"http://"] || [result hasPrefix:@"https://"]) return nil;
    return result.length > 0 ? result : nil;
}

- (UIImage *)decodeImageFromBase64:(NSString *)base64 {
    NSData *data = [[NSData alloc] initWithBase64EncodedString:base64
                                                       options:NSDataBase64DecodingIgnoreUnknownCharacters];
    if (!data) return nil;
    return [UIImage imageWithData:data];
}

- (NSUInteger)approximateCostForImage:(UIImage *)image {
    if (!image) return 0;
    CGFloat scale = image.scale > 0 ? image.scale : 1.0;
    CGFloat w = image.size.width  * scale;
    CGFloat h = image.size.height * scale;
    return (NSUInteger)(w * h * 4);
}

#pragma mark - Disco

- (NSString *)diskPathForPersonId:(NSString *)personId {
    NSCharacterSet *safe = [NSCharacterSet alphanumericCharacterSet];
    NSMutableString *clean = [NSMutableString stringWithCapacity:personId.length];
    for (NSUInteger i = 0; i < personId.length; i++) {
        unichar c = [personId characterAtIndex:i];
        [clean appendFormat:@"%C", [safe characterIsMember:c] ? c : (unichar)'_'];
    }
    NSString *fileName = [clean stringByAppendingPathExtension:@"png"];
    return [self.diskFolderPath stringByAppendingPathComponent:fileName];
}

- (UIImage *)loadFromDiskForPersonId:(NSString *)personId {
    NSString *path = [self diskPathForPersonId:personId];
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) return nil;
    // El TTL global se aplica en purgeExpiredDiskEntries al iniciar la app;
    // omitimos el check de fecha aquí para evitar syscalls extra en el hot path.
    return [UIImage imageWithData:data];
}

- (void)saveImageToDisk:(UIImage *)image forPersonId:(NSString *)personId {
    if (!image) return;
    NSData *png = UIImagePNGRepresentation(image);
    if (!png) return;
    NSString *path = [self diskPathForPersonId:personId];
    [png writeToFile:path atomically:YES];
}

- (void)purgeExpiredDiskEntries {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray *files = [fm contentsOfDirectoryAtPath:self.diskFolderPath error:nil];
    if (!files) return;
    NSDate *now = [NSDate date];
    for (NSString *name in files) {
        NSString *path = [self.diskFolderPath stringByAppendingPathComponent:name];
        NSDictionary *attrs = [fm attributesOfItemAtPath:path error:nil];
        NSDate *modDate = attrs[NSFileModificationDate];
        if (modDate && [now timeIntervalSinceDate:modDate] > kDiskTTLSeconds) {
            [fm removeItemAtPath:path error:nil];
        }
    }
}

@end
