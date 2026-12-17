//
//  EmployeePhotoCache.h
//  KokoTemplate
//
//  Caché compartido de fotos de empleados (módulo Vacaciones).
//  Memoria (NSCache) + disco (NSCachesDirectory, TTL 24h) + coalescing de requests.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EmployeePhotoCache : NSObject

+ (instancetype)sharedCache;

/// Lectura síncrona sólo desde memoria. Retorna nil si no está cargada.
- (nullable UIImage *)cachedImageForPersonId:(NSString *)personId;

/// Resuelve la foto: memoria → disco → API. completion siempre se invoca en main thread.
/// Si varias llamadas piden el mismo personId en paralelo, sólo se hace 1 request.
- (void)imageForPersonId:(NSString *)personId
              completion:(nullable void(^)(UIImage * _Nullable image))completion;

/// Guarda una foto que vino inline en una respuesta (sin tocar el WS de foto).
- (void)storeBase64:(nullable NSString *)base64 forPersonId:(NSString *)personId;

/// Libera solo memoria. Conserva el disco.
- (void)clearMemory;

/// Borra memoria y disco. Para logout / cambio de sesión.
- (void)clearAll;

@end

NS_ASSUME_NONNULL_END
