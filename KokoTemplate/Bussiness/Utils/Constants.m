//
//  Constants.m
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "Constants.h"

@implementation Constants


#if DEVELOPMENT
NSString *const FIR_BASE_SCHEME = @"kokoestandardappdev";

#else
NSString *const FIR_BASE_SCHEME = @"kokoestandardappdev";

#endif

#pragma mark - SERVICES URL's
//apiCapchaKey
NSString *const KEY_API_CAPTCHA = @"6LeeAYEeAAAAAEzsSI5iCI7FkoWcO8uYeDrXoMLP";
// REGISTER
NSString *const URL_REGISTER_WITH_MAIL = @"api/register";
// COPPEL CARTAS LABORALES
NSString *const URL_CARTAS_CONFIG = @"cartasConfig";
NSString *const URL_CARTAS_GENERAR = @"cartasGenerar";
NSString *const URL_CARTAS_VISTAPREVIA = @"cartasVistaPrevia";
NSString *const URL_CARTAS_VALIDAR_FIRMA = @"cartasValidarFirma";
// COPPEL LOGIN
NSString *const URL_LOGIN_WITH_MAIL = @"inicioSesion";
//NSString *const URL_FORGET_PASSWORD = @"RecuperaContraTest";
NSString *const URL_FORGET_PASSWORD = @"recuperacontra";
// COPPEL FONDO AHORRO CONSULTA
NSString *const URL_SAVING_FUND = @"fondoAhorroConsulta";
NSString *const URL_WITHDRAWSAVINGS = @"fondoConsulta";
// COPPEL PERFIL
NSString *const URL_PROFILE = @"perfilColaboradorConsulta";
// COPPEL COMPROBANTES
NSString *const URL_COMPROBANTE_NOMINA = @"comprobantesNomina";
NSString *const URL_COMPROBANTES_PAGO = @"comprobantesdepago";
NSString *const URL_COMPROBANTES_NOMINA = @"comprobantes_nomina";
NSString *const URL_COMPROBANTE_FONDO = @"comprobantesFondoAhorro";
NSString *const URL_COMPROBANTE_GASOLINA = @"comprobantesGasolina";
NSString *const URL_COMPROBANTE_UTILIDADES = @"comprobantes_utilidades";
NSString *const URL_COMPROBANTE_AGUINALDO = @"comprobantes_aguinaldo";
NSString *const URL_COMPROBANTE_PENSION = @"comprobantesPensionAlimenticia";
//COPPEL BENEFICIOS
NSString *const URL_BENEFICIOS = @"beneficiosConsulta";
//GASTOS DE VIAJE
NSString *const URL_GASTO_DE_VIAJE = @"gastosViajeConsulta";
//Vacaciones
NSString *const URL_HOLIDAYS = @"vacacionesConsulta";
//Universidad
NSString *const URL_COLLAGE = @"obtenerservicios";
//COPPEL COMUNICADOS
NSString *const URL_NOTICES = @"comunicados";
//COPPEL HOME
NSString *const URL_HOME = @"home";
//COPPEL VISIONARIOS
NSString *const URL_VISIONARIOS = @"visionarios";
//COPPEL ENCUESTAS
NSString *const URL_ENCUESTAS = @"encuestas";
//COPPEL QUEDATE EN CASA
NSString *const URL_QUEDATECASA = @"colaboradorencasa";
//COPPEL QR
NSString *const URL_VALIDACION_QR = @"qrcode";
//COPPEL VISITA SECCION TIEMPO
NSString *const URL_SECTION_TIME = @"tiempovisitaseccion";
//COPPEL PRIMA VACACIONAL
NSString *const URL_HOLIDAY_BONUS = @"primavacacional";
//COPPEL HUELLAS ADICIONALES
NSString *const URL_ADDITIONALS = @"huellasadicionales";
//COPPEL CLIMA ORGANIZACIONAL
NSString *const URL_WHEATER = @"https://www.haydata.com/MiExperienciaCoppel";
//COPPEL COCREA
//COPPEL MIS MOVIMIENTOS
NSString *const URL_MYMOVEMENTS = @"fondoAhorroMovimientos";
//COPPEL Vacantes
NSString *const URL_VACANTS = @"v3/obtenerservicios";
//COPPEL LOGIN APPS
NSString *const URL_LOGIN_APPS = @"v3/loginAplicacionesColaborapp";
//COPPEL LINEA DE DENUNCIA
NSString *const URL_LINEA_DENUNCIA = @"https://coppel.amitaisystem.com";
//COPPEL Calculadora
NSString *const URL_CALCULATOR = @"v4/Calculadora";
//COPPEL semanas cotizadas
NSString *const URL_CALCULATOR_WEEKS = @"v4/SemanasCotizadas";
//COPPEL Servicio pasos
NSString *const URL_CALCULATOR_STEP = @"v4/paso";
//COPPEL rating calculadora
NSString *const URL_CALCULATOR_RATING = @"v4/calificacion";

NSString *const URL_SOCIAL_LOGIN = @"api/social_auth";
NSString *const URL_REFRESH_TOKEN = @"api/refresh";
NSString *const URL_LEGALS = @"api/legal/all";
NSString *const URL_LOGOUT = @"/api/logout";
NSString *const URL_UPDATA_USER_INFO = @"api/user/update";
NSString *const URL_GET_CONTENT = @"api/post/all";
NSString *const URL_GET_FAQ = @"api/faq/all";
NSString *const URL_GET_CONTACTS = @"api/contact/all";
NSString *const URL_GET_USER_INFO = @"api/user/profile";
NSString *const URL_RESTORE_PASSWORD = @"api/restore_password";
NSString *const URL_CHANGE_PASSWORD = @"api/reset_password";
NSString *const URL_USER_DELETE = @"api/user/";
NSString *const URL_LANGUAGE = @"api/language/";
NSString *const URL_CONFIGURATION = @"api/configuration";
NSString *const URL_FEATURED_IMAGE = @"api/featured_image/all";
NSString *const URL_GET_TUTORIAL = @"api/tutorial/";
NSString *const URL_POST_CONTACTS = @"api/contact/";
NSString *const URL_LIST_LANGUAGE = @"api/list_languages";

// Change when have the real service
NSString *const URL_GET_ALERT_MESSAGES = @"api/show_alerts/";

//Prima vacacional
NSString *const URL_GET_HOLIDAYS_BONUS = @"primaVacacional";
NSString *const URL_HOLIDAYS_BONUS_DATES = @"primaVacacionalFechaPago";
NSString *const URL_SAVE_HOLIDAYS_BONUS = @"primaVacacionalGuardarFecha";


#pragma mark - DateFormats
NSString *const DEFAULT_DATE_FORMAT = @"dd-MM-yyyy HH:mm";

#pragma mark - Regex
NSString *const RGX_ALPHANUMERIC = @"^[a-zA-Z0-9áéíóú]*$";
NSString *const RGX_NUMBERS      = @"^([0-9]+)?(\\.([0-9]{1,2})?)?$";
NSString *const RGX_EMAIL        = @"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,6}$";
NSString *const RGX_EASYPASS     = @"(.{6,100})";
NSString *const RGX_HARDPASS     = @"((?=.*\\d)(?=.*[a-z])(?=.*[A-Z]).{8,100})";
NSString *const RGX_ALPHA        = @"^[a-zA-ZÀ-ÿ\\s']+$";
NSString *const RGX_DATE         = @"(^(((0[1-9]|1[0-9]|2[0-8])[\\/](0[1-9]|1[012]))|((29|30|31)[\\/](0[13578]|1[02]))|((29|30)[\\/](0[4,6,9]|11)))[\\/](19|[2-9][0-9])\\d\\d$)|(^29[\\/]02[\\/](19|[2-9][0-9])(00|04|08|12|16|20|24|28|32|36|40|44|48|52|56|60|64|68|72|76|80|84|88|92|96)$)";

#pragma mark - User Definitions
NSString *const SESSION_TOKEN    = @"token";

#pragma mark - AO
NSString *const DEFAULT_K    = @"7YNmfimzt0txu9IuUvf9GQbTYIKJFJT1";

#pragma mark - Constants
#if DEVELOPMENT
NSString *const DEFAULT_URL_DOMAIN = @"kstdev://";
#else
NSString *const DEFAULT_URL_DOMAIN = @"kst://";
#endif
#pragma mark - Button Styles
int const BORDER_RADIOUS = 5;

@end
