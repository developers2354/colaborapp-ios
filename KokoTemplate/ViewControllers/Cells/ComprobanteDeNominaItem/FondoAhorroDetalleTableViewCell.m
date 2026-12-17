//
//  FondoAhorroDetalleTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 18/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "FondoAhorroDetalleTableViewCell.h"

@implementation FondoAhorroDetalleTableViewCell{
    int baseHeight;
}

@synthesize topTitle;
@synthesize topAmmount;
@synthesize imgExpand;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    baseHeight = 50;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void) configureTopData:(NSMutableArray*) data topValue:(NSArray*)top andSection:(int) section title:(NSString*) title {
    if (data.count > 0) {
        NSString *identifyer = [data objectAtIndex:0];
        NSString *titulo = [NSString stringWithFormat:@"%@", top];
        if([identifyer isEqualToString:@"CuentaCorriente"]){
            topTitle.text = @"Cuenta corriente";
            topAmmount.text = titulo;
        } else if([identifyer isEqualToString:@"FondoEmpresas"]){
            topTitle.text = @"Fondo Empresa";
            topAmmount.text = titulo;
        } else if([identifyer isEqualToString:@"FondoColaborador"]){
            topTitle.text = @"Fondo Trabajador";
            topAmmount.text = titulo;
        } else if([identifyer isEqualToString:@"AhorroAdicional"]){
            topTitle.text = @"Ahorro adicional";
            topAmmount.text = titulo;
        }else if([identifyer isEqualToString:@"Margenes"]){
            topTitle.text = @"Margenes";
            topAmmount.text = @"";
        }else if([identifyer isEqualToString:@"AutoCop"]){
            topTitle.text = @"Autocop";
            topAmmount.text = titulo;
        }else if([identifyer isEqualToString:@"AhorroAdicional2"]){
            topTitle.text = @"Ahorro adicional especial";
            topAmmount.text = titulo;
        }else if([identifyer isEqualToString:@"FaerEmpresa"]){
            topTitle.text = title ?: @"Fondo Empresa Faer";
            topAmmount.text = titulo;
        }else if([identifyer isEqualToString:@"FaerColaborador"]){
            topTitle.text = title ?: @"Fondo Trabajador Faer";
            topAmmount.text = titulo;
        }
        
        for(int i = 1; i < data.count;i++){
            FondoAhorroPayrollDetailViewController *detailView = [[FondoAhorroPayrollDetailViewController alloc] initWithNibName:@"FondoAhorroPayrollDetailViewController" bundle:[NSBundle mainBundle]];
            [detailView loadViewIfNeeded];
            FondoDeAhorroDetalleVO *detalle = [data objectAtIndex:i];
            if([identifyer isEqualToString:@"CuentaCorriente"]){
                [detailView configureTitle:detalle.CuentaCorrientedes andAmmount:detalle.CuentaCorrienteimp];
            } else if([identifyer isEqualToString:@"FondoEmpresas"]){
                [detailView configureTitle:detalle.fondoEmpdes andAmmount:detalle.fondoEmpimp];
            } else if([identifyer isEqualToString:@"FondoColaborador"]){
                [detailView configureTitle:detalle.fondotrabajadordes andAmmount:detalle.fondotrabajado];
            } else if([identifyer isEqualToString:@"AhorroAdicional"]){
                [detailView configureTitle:detalle.ahorroadicionaldes andAmmount:detalle.ahorroadicional];
            }else if([identifyer isEqualToString:@"Margenes"]){
                NSString *nameCredito = [NSString stringWithFormat:@"%@", detalle.margen_Credito_des];
                if ([nameCredito isEqualToString:@"(null)"]) {
                    NSString *nameCompra = [NSString stringWithFormat:@"%@", detalle.margen_Compra_des];
                    [detailView configureTitle:nameCompra andAmmount:detalle.margen_Compra_imp];
                } else {
                    [detailView configureTitle:detalle.margen_Credito_des andAmmount:detalle.margen_Credito_imp];
                }
            }else if([identifyer isEqualToString:@"AutoCop"]){
                [detailView configureTitle:detalle.auntocopdes andAmmount:detalle.auntocopimp];
            }else if([identifyer isEqualToString:@"AhorroAdicional2"]){
                [detailView configureTitle:detalle.ahorroadicional2des andAmmount:detalle.ahorroadicional2];
            }else if([identifyer isEqualToString:@"FaerEmpresa"]){
                [detailView configureTitle:detalle.faerEmpresaDes andAmmount:detalle.faerdesimpempresa];
            }else if([identifyer isEqualToString:@"FaerColaborador"]){
                [detailView configureTitle:detalle.faerColaboradorDes andAmmount:detalle.faerdesimpempleado];
            }
            
            detailView.view.frame = CGRectMake(0, baseHeight * i, self.frame.size.width, 50);
            detailView.view.clipsToBounds = YES;
            [self.contentView addSubview:detailView.view];
            [self.contentView bringSubviewToFront:detailView.view];
            
        }
        [self layoutSubviews];
    }
    
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.clipsToBounds = YES;
}

@end
