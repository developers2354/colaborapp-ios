//
//  DetailControlColaboratorVO.h
//  KokoTemplate
//
//  Equivalente iOS de DetailControlColaboratorResponse (Android/Kotlin)
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

// Equivalente de DetailControlColaboratorResponse.Balance
@interface BalanceVO : BaseWSResponseVO
// JSON: "saldo_total" | "saldoTotal" | "SaldoTotal"
@property (nonatomic, strong) NSString *saldo_total;
@end


// Equivalente de DetailControlColaboratorResponse.Response
// JSON admite PascalCase ("GastoAutorizado") o camelCase ("gastoAutorizado")
@interface DetailControlColaboratorVO : BaseWSResponseVO

// Array de RequestDetailVO
@property (nonatomic, strong) NSMutableArray *GastoAutorizado;

// Array de RequestDetailVO
@property (nonatomic, strong) NSMutableArray *GastoComprobado;

// Array de RequestDetailVO
@property (nonatomic, strong) NSMutableArray *Faltante;

// Array de DevolutionVO
@property (nonatomic, strong) NSMutableArray *Devoluciones;

// Array de BalanceVO
@property (nonatomic, strong) NSMutableArray *SaldoTotal;

// Array de ReasonTravelVO
@property (nonatomic, strong) NSMutableArray *MotivoViaje;

// Array de ItineraryVO
@property (nonatomic, strong) NSMutableArray *Itinerario;

// Array de ItinerayMultiVO
@property (nonatomic, strong) NSMutableArray *ItinerarioMulticiudad;

// Array de AditionalTravellerVO
@property (nonatomic, strong) NSMutableArray *ViajerosAdicionales;

// Array de AcomodationVO
@property (nonatomic, strong) NSMutableArray *TipoHospedaje;

// Array de ObservationVO
@property (nonatomic, strong) NSMutableArray *Observaciones;

// Array de MotivoRechazoVO
@property (nonatomic, strong) NSMutableArray *MotivoRechazo;

// Array de FotoPerfilVO
@property (nonatomic, strong) NSMutableArray *FotoPerfil;

@property (nonatomic, assign) NSInteger Estado;

@property (nonatomic, strong) NSString *Mensaje;

@end

NS_ASSUME_NONNULL_END
