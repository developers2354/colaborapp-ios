//
//  ConvencionesControlViewViewController.m
//  KokoTemplate
//
//  Created by Francisca Romero Valverde on 03/10/25.
//  Copyright © 2025 Coppel. All rights reserved.
//

#import "ConvencionesControlViewViewController.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageDownloader.h>

@interface ConvencionesControlViewViewController (){
    SDWebImageDownloader *manager;
}
@property (weak, nonatomic) IBOutlet UIView *VistaDetalles;
@property (weak, nonatomic) IBOutlet UIView *ViewTituloConvencion;
@property (weak, nonatomic) IBOutlet UIImageView *imgBannerConvencion;
@property (weak, nonatomic) IBOutlet UIImageView *imgViewBannerConvencion;
@property (weak, nonatomic) IBOutlet UILabel *lblNombre;
@property (strong, nonatomic) IBOutlet UILabel *lblVuleoIda;
@property (weak, nonatomic) IBOutlet UILabel *lblNombrePareja;
@property (weak, nonatomic) IBOutlet UILabel *lblHotel;
@property (weak, nonatomic) IBOutlet UILabel *lblChekIn;
@property (weak, nonatomic) IBOutlet UILabel *lblCheckOut;
@property (weak, nonatomic) IBOutlet UILabel *lblVueloRegreso;
@property (weak, nonatomic) IBOutlet UILabel *lblTituloConvencion;

@end

@implementation ConvencionesControlViewViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    manager = [SDWebImageDownloader sharedDownloader];
    [self cargarImagen];
    [self configurarVista];
    // Do any additional setup after loading the view from its nib.
}
- (void)configurarVista {
    self.VistaDetalles.layer.cornerRadius = 15.0;
    self.ViewTituloConvencion.layer.cornerRadius = 15.0;
    self.imgViewBannerConvencion.layer.cornerRadius = 15.0;
    
    self.lblTituloConvencion.text = self.convencionVo.nom_convencion;
    // Asigna los valores de las propiedades a los elementos de la UI
    self.lblNombre.text = self.convencionVo.nombre_completo;
    self.lblNombrePareja.text = self.convencionVo.nombre_acompanante_completo;
    self.lblHotel.text = self.convencionVo.hotel_asignado;
    self.lblChekIn.text = self.convencionVo.hora_reservacion_entrada;
    self.lblCheckOut.text = self.convencionVo.hora_reservacion_salida;
    self.lblVueloRegreso.text = self.convencionVo.vuelo_regreso;
    self.lblVuleoIda.text = self.convencionVo.vuelo_ida;
    [self suscribeTopic:self.convencionVo.nom_convencion];
}
-(void)cargarImagen{
    FIRStorage *storage = [FIRStorage storage];
    FIRStorageReference *storageRef = [storage reference];

      BOOL startsWithHttps = [self.convencionVo.url_banner hasPrefix:@"https://"];
      if (startsWithHttps) {
          NSLog(@"La URL comienza con https");
          NSString* webStringURL = [self.convencionVo.url_banner stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
          [_imgBannerConvencion sd_setImageWithURL:[NSURL URLWithString:webStringURL]];
      } else {
          NSLog(@"La URL no comienza con https");
          FIRStorageReference *fileRef = [storageRef child:self.convencionVo.url_banner];
          BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:self.convencionVo.url_banner];
        
          if (imageInCache) {
              UIImage *image = [[SDImageCache sharedImageCache] imageFromCacheForKey:self.convencionVo.url_banner];
              [self->_imgBannerConvencion setImage:image];
          } else {
              [fileRef downloadURLWithCompletion:^(NSURL *URL, NSError *error) {
                  [self->manager downloadImageWithURL:URL  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
                      if (image) {
                          
                          [[SDImageCache sharedImageCache] storeImage:image forKey:self.convencionVo.url_banner completion:nil];
                          [self->_imgBannerConvencion setImage:image];
                      } else {
                          NSLog(@"%@ : flowing-Url:- %@", error, URL.absoluteString);
                      }
                  }];
              }];
          }
          
      }
}
- (IBAction)btnOnUpInside:(id)sender {
    NSDictionary *links = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"links_externos"];
    NSString *url = [links valueForKey:@"url_convencion_micrositio"];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url] options:@{} completionHandler:^(BOOL success) {}];
}

-(void)suscribeTopic:(NSString*)topicP{
    NSString *topic = [topicP stringByReplacingOccurrencesOfString:@" " withString:@"_"];
    [[FIRMessaging messaging] subscribeToTopic:topic  completion:^(NSError * _Nullable error) {
        if (error != nil) {
            NSLog(@"Error al registrar : %@",topic);
        } else {
            NSLog(@"Device registrado : %@",topic);
        }
    }];
}


@end
