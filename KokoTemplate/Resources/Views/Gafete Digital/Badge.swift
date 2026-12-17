//
//  Badge.swift
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 23/09/25.
//  Copyright © 2025 Coppel. All rights reserved.
//

import UIKit
import SVGKit

import SDWebImage
import SDWebImageSVGCoder

class gafete: UIView {
    
    var nombrebackVerticalMultiplier: CGFloat = 1.35
    
    let shadowContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.backgroundColor = .clear
        view.clipsToBounds = false
        return view
    }()
    
    let frontBadge: UIView = {
        let view = UIView()
        //view.backgroundColor = UIColor(named: "Bancoppel")
        view.layer.cornerRadius = 20
        view.clipsToBounds = false
        //view.layer.borderWidth = 5
        return view
    }()
    
    let backBadge: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.clipsToBounds = false
        //view.layer.borderWidth = 5
        view.isHidden = true
        return view
    }()
    
    //Elementos front
    let frontLogo: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.tintColor = .white
        imageView.image = UIImage(named: "")?.withRenderingMode(.alwaysOriginal)
        return imageView
    }()
    
    
    let circulo: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 135
        return view 
    }()
    
    let labelFront: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = UIColor(named: "Bancoppel")
        
        label.font = UIFont(name: "Sharp Sans Disp No2", size: 36.0)
        label.numberOfLines = 0
        return label
    }()
    //Elementos back
    let backLogo: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.tintColor = .systemBlue
        imageView.image = UIImage(named: "")
        return imageView
    }()
    
    let sello: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.image = UIImage(named: "coppelreversa")
        return imageView
    }()
    
    
    let nombreback: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = UIColor(named: "Bancoppel")
        //label.font = UIFont.systemFont(ofSize: 25, weight: .regular)
        label.font = UIFont(name: "Monosten Pro", size: 25)
        //label.font = UIFont.systemFont(ofSize: 25)
        return label
    }()
    
    let numemp: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = UIColor(named: "Bancoppel")
        //label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.font = UIFont(name: "Monosten Pro", size: 16)
        let rotationAngle = CGFloat.pi / 2
        label.transform = CGAffineTransform(rotationAngle: rotationAngle)
        return label
    }()
    
    let nss: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = UIColor(named: "Bancoppel")
        //label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.font = UIFont(name: "Monosten Pro", size: 16)
        let rotationAngle = CGFloat.pi / 2
        label.transform = CGAffineTransform(rotationAngle: rotationAngle)
        return label
    }()
    
    private var isFlipped = false
    private var isFlipped2 = true
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        animacion()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        addSubview(shadowContainerView)
        shadowContainerView.addSubview(frontBadge)
        shadowContainerView.addSubview(backBadge)
        
        backBadge.insertSubview(sello, at: 0)
        frontBadge.insertSubview(frontLogo, at: 0)
        frontBadge.addSubview(circulo)
        frontBadge.addSubview(labelFront)
        
        //backBadge.addSubview(backLogo)
        backBadge.addSubview(nombreback)
        backBadge.addSubview(numemp)
        backBadge.addSubview(nss)
        
        
        [frontBadge, backBadge, frontLogo, circulo, labelFront, backLogo, sello, nombreback, numemp, nss, shadowContainerView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            shadowContainerView.topAnchor.constraint(equalTo: self.topAnchor),
            shadowContainerView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            shadowContainerView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            shadowContainerView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
        ])
        
        NSLayoutConstraint.activate([
            frontBadge.topAnchor.constraint(equalTo: shadowContainerView.topAnchor),
            frontBadge.leadingAnchor.constraint(equalTo: shadowContainerView.leadingAnchor),
            frontBadge.trailingAnchor.constraint(equalTo: shadowContainerView.trailingAnchor),
            frontBadge.bottomAnchor.constraint(equalTo: shadowContainerView.bottomAnchor),
            
            backBadge.topAnchor.constraint(equalTo: shadowContainerView.topAnchor),
            backBadge.leadingAnchor.constraint(equalTo: shadowContainerView.leadingAnchor),
            backBadge.trailingAnchor.constraint(equalTo: shadowContainerView.trailingAnchor),
            backBadge.bottomAnchor.constraint(equalTo: shadowContainerView.bottomAnchor)
        ])
        
        NSLayoutConstraint.activate([
            frontLogo.topAnchor.constraint(equalTo: backBadge.topAnchor),
            frontLogo.bottomAnchor.constraint(equalTo: backBadge.bottomAnchor),
            frontLogo.leadingAnchor.constraint(equalTo: backBadge.leadingAnchor),
            frontLogo.trailingAnchor.constraint(equalTo: backBadge.trailingAnchor),
            
            circulo.centerXAnchor.constraint(equalTo: frontBadge.centerXAnchor, constant: 0),
            circulo.centerYAnchor.constraint(equalTo: frontBadge.centerYAnchor, constant: 39),
            circulo.heightAnchor.constraint(equalToConstant: 279),
            circulo.widthAnchor.constraint(equalToConstant: 279),
            
            labelFront.centerXAnchor.constraint(equalTo: circulo.centerXAnchor),
            labelFront.centerYAnchor.constraint(equalTo: circulo.centerYAnchor),
            labelFront.widthAnchor.constraint(equalTo: circulo.widthAnchor, multiplier: 0.9)
        ])
        
        labelFront.numberOfLines = 0
        labelFront.lineBreakMode = .byWordWrapping
        
        let numempVerticalMultiplier: CGFloat = 0.35
        let nssVerticalMultiplier: CGFloat = 1.65
        let horizontalMultiplier: CGFloat = 0.10
        let horizontalMarginLeading: CGFloat = 40
        let horizontalMarginTrailing: CGFloat = -20
        
        
        NSLayoutConstraint.activate([
            sello.topAnchor.constraint(equalTo: backBadge.topAnchor),
            sello.bottomAnchor.constraint(equalTo: backBadge.bottomAnchor),
            sello.leadingAnchor.constraint(equalTo: backBadge.leadingAnchor),
            sello.trailingAnchor.constraint(equalTo: backBadge.trailingAnchor),
            
            /*
            backLogo.topAnchor.constraint(equalTo: backBadge.topAnchor, constant: -5),
            backLogo.centerXAnchor.constraint(equalTo: backBadge.centerXAnchor),
            backLogo.heightAnchor.constraint(equalToConstant: 360),
            backLogo.widthAnchor.constraint(equalToConstant: 360),
             */
            
            nombreback.leadingAnchor.constraint(equalTo: backBadge.leadingAnchor, constant: horizontalMarginLeading),
            nombreback.trailingAnchor.constraint(equalTo: backBadge.trailingAnchor, constant: horizontalMarginTrailing),
            
            NSLayoutConstraint(item: nombreback,
                               attribute: .centerY,
                               relatedBy: .equal,
                               toItem: backBadge,
                               attribute: .centerY,
                               multiplier: nombrebackVerticalMultiplier,
                               constant: 0
            ),
            
            // --- numemp ---
                
                // ⭐ Horizontal Porcentual (Usando el centro X con multiplicador)
                NSLayoutConstraint(item: numemp,
                                   attribute: .centerX,
                                   relatedBy: .equal,
                                   toItem: self,
                                   attribute: .centerX,
                                   multiplier: horizontalMultiplier,
                                   constant: 0),
                
                // Vertical Porcentual (Usando el centro Y con multiplicador - bajo nivel)
                NSLayoutConstraint(item: numemp,
                                   attribute: .centerY,
                                   relatedBy: .equal,
                                   toItem: self,
                                   attribute: .centerY,
                                   multiplier: numempVerticalMultiplier,
                                   constant: 0),
                
                // Restricción de ancho máximo (Mantiene el control para que no se salga del borde derecho)
                numemp.trailingAnchor.constraint(lessThanOrEqualTo: backBadge.trailingAnchor, constant: -20),
                
                // --- nss ---
                
                // ⭐ Horizontal Porcentual (Usando el centro X con multiplicador)
                NSLayoutConstraint(item: nss,
                                   attribute: .centerX,
                                   relatedBy: .equal,
                                   toItem: self,
                                   attribute: .centerX,
                                   multiplier: horizontalMultiplier,
                                   constant: 0),
                
                // Vertical Porcentual (Usando el centro Y con multiplicador - bajo nivel)
                NSLayoutConstraint(item: nss,
                                   attribute: .centerY,
                                   relatedBy: .equal,
                                   toItem: self,
                                   attribute: .centerY,
                                   multiplier: nssVerticalMultiplier,
                                   constant: 0),
                                   
                // Restricción de ancho máximo
                nss.trailingAnchor.constraint(lessThanOrEqualTo: backBadge.trailingAnchor, constant: -20)
            /*
            numemp.centerXAnchor.constraint(equalTo: backBadge.centerXAnchor, constant: -155),
            numemp.centerYAnchor.constraint(equalTo: backBadge.centerYAnchor, constant: -205),
            
            nss.centerXAnchor.constraint(equalTo: backBadge.centerXAnchor, constant: -155),
            nss.centerYAnchor.constraint(equalTo: backBadge.centerYAnchor, constant: 195),
             */
        ])
        nombreback.numberOfLines = 0
        nombreback.lineBreakMode = .byWordWrapping
        setupShadows()
    }
    
    
    
    private func animacion() {
        let gesto = UIPanGestureRecognizer(target: self, action: #selector(arrastrar(_:)))
        self.addGestureRecognizer(gesto)
        self.isUserInteractionEnabled = true
    }
    
    @objc private func arrastrar(_ gesto: UIPanGestureRecognizer) {
        
        // --- Configuración ---
        let flipThreshold: CGFloat = 20.0
        let totalDuration: TimeInterval = 0.9 
        let halfDuration = totalDuration / 2
        let scale: CGFloat = 1.0
        let perspectiveValue: CGFloat = -1.0 / 3000.0
        
        let translation = gesto.translation(in: self)
        let layer = self.shadowContainerView.layer
        let originalOpacity: Float = 1.0
        
        
        switch gesto.state {
        case .began, .changed:
            
            if abs(translation.x) > 10 && layer.shadowOpacity > 0 {
                 // Usamos .beginFromCurrentState para que no se traba si ya se estaba animando
                UIView.animate(withDuration: 0.2, delay: 0, options: .beginFromCurrentState) {
                    layer.shadowOpacity = 0.0
                }
            }
            
        case .ended, .cancelled:
            let velocity = gesto.velocity(in: self).x
            
            let isFastSwipe = abs(velocity) > 500 // Detecta un "flick" rápido
            let isLongDrag = abs(translation.x) > flipThreshold
            
            if isLongDrag || isFastSwipe {
                
                let direction: CGFloat = (translation.x < 0 || velocity < 0) ? -1 : 1
                self.shadowContainerView.layer.shouldRasterize = false
                
                UIView.animate(withDuration: halfDuration, delay: 0, options: .curveEaseIn, animations: {
                    
                    var transform = CATransform3DIdentity
                    transform.m34 = perspectiveValue
                    transform = CATransform3DRotate(transform, .pi / 2 * direction, 0, 1, 0)
                    transform = CATransform3DScale(transform, scale, scale, 1)
                    
                    self.shadowContainerView.layer.transform = transform
                    self.shadowContainerView.layer.shadowOpacity = 0.0
                    
                }, completion: { _ in
                    
                    // --- PUNTO MEDIO ---
                    self.isFlipped.toggle()
                    self.frontBadge.isHidden = self.isFlipped
                    self.backBadge.isHidden = !self.isFlipped
                    
                    var transformBack = CATransform3DIdentity
                    transformBack.m34 = perspectiveValue
                    transformBack = CATransform3DRotate(transformBack, -.pi / 2 * direction, 0, 1, 0)
                    transformBack = CATransform3DScale(transformBack, scale, scale, 1)
                    
                    self.shadowContainerView.layer.transform = transformBack
                    
                    UIView.animate(withDuration: halfDuration, delay: 0, options: .curveEaseOut, animations: {
                        self.shadowContainerView.layer.transform = CATransform3DIdentity
                    }, completion: { _ in
                        self.shadowContainerView.layer.shouldRasterize = true
                        UIView.animate(withDuration: 0.2) {
                            layer.shadowOpacity = originalOpacity
                        }
                    })
                })
                
            } else {
                // El usuario no arrastró suficiente, regresamos la sombra (Cancelación)
                UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
                    layer.shadowOpacity = originalOpacity
                }, completion: nil)
            }
            
        default:
            break
        }
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let panGesture = gestureRecognizer as? UIPanGestureRecognizer {
            let velocity = panGesture.velocity(in: self)
            
            // Si el movimiento horizontal es mayor al vertical, activamos NUESTRO gesto.
            // Si es vertical, dejamos que la tabla haga scroll.
            return abs(velocity.x) > abs(velocity.y)
        }
        return true
    }
        
    private func setupShadows() {
        let shadowColor = UIColor.black.withAlphaComponent(0.4).cgColor
        let containerLayer = shadowContainerView.layer
        
        containerLayer.shadowColor = shadowColor
        containerLayer.shadowOpacity = 1
        
        if #available(iOS 18.0, *) {
            containerLayer.shadowOffset = CGSize(width: 8, height: 6) //-25
            containerLayer.shadowRadius = 4
            
            containerLayer.shouldRasterize = true
            containerLayer.rasterizationScale = UIScreen.main.scale
        } else {
            containerLayer.shadowOffset = CGSize(width: 8, height: 6)
            containerLayer.shadowRadius = 4
            
            containerLayer.shouldRasterize = true
            containerLayer.rasterizationScale = UIScreen.main.scale
        }
    }
    
    
    
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        if shadowContainerView.bounds.width > 0 {
            let originalBounds = shadowContainerView.bounds
            let heightReduction: CGFloat = -10  //55
            
            let reducedRect = CGRect(
                x: originalBounds.origin.x,
                y: originalBounds.origin.y + heightReduction,
                width: originalBounds.width,
                height: originalBounds.height - heightReduction 
            )
            if #available(iOS 18.0, *) {
                    shadowContainerView.layer.shadowPath = UIBezierPath(
                        roundedRect: reducedRect,
                        cornerRadius: 20
                    ).cgPath
                       
                    shadowContainerView.layer.shouldRasterize = false
                }
        }
         
    }
    
    @objc func configureLocal(name: String, namebacks: String, nses:String, numempleado: String, frontal: String, reverso: String) {
        labelFront.text = name
        nombreback.text = namebacks
        nss.text = nses
        numemp.text = numempleado
        
        frontLogo.image = UIImage(named: frontal)
        sello.image = UIImage(named: reverso)
    }
    
    @objc func configure(name: String, namebacks: String, nses:String, numempleado: String, urlFrontal: URL?, urlReverso: URL?) {
        labelFront.text = name
        nombreback.text = namebacks
        nss.text = nses
        numemp.text = numempleado
        /*
        if let url = urlFrontal {
            loadSVGFromURLSD(url, into: frontLogo, placeholderName: "coppelfrente")
        } else {
            frontLogo.image = UIImage(named: "aforecoppelfrente")
        }
        
        if let url = urlReverso {
            loadSVGFromURLSD(url, into: sello, placeholderName: "coppelreversa")
        } else {
            sello.image = UIImage(named: "aforecoppelreversa")
        }*/
    }
    
    public func loadSVGFromURLSD(_ url: URL?, into imageView: UIImageView, placeholderName: String) {
        
        var placeholder: UIImage? = nil
        if !placeholderName.isEmpty {
            placeholder = UIImage(named: placeholderName)
        }

        // 1. Si no hay URL, ponemos placeholder y salimos (Protegido en Main Thread)
        guard let finalURL = url else {
            DispatchQueue.main.async {
                imageView.image = placeholder
            }
            return
        }

        // 2. Detectar si es archivo local (Offline)
        let isLocalFile = finalURL.isFileURL

        let options: SDWebImageOptions = [.scaleDownLargeImages, .queryMemoryData]
        
        let context: [SDWebImageContextOption: Any] = [
            .imageThumbnailPixelSize: imageView.bounds.size
        ]

        // 3. Ejecución en Hilo Principal para UI
        DispatchQueue.main.async {
            
            let cacheKey = finalURL.absoluteString
            if isLocalFile {
                imageView.sd_imageIndicator = nil
            } else {
                 imageView.sd_imageIndicator = SDWebImageActivityIndicator.grayLarge
            }

            imageView.sd_setImage(
                with: finalURL,
                placeholderImage: placeholder,
                options: options,
                context: context,
                progress: nil,
                completed: { [weak imageView] (image: UIImage?, error: Error?, cacheType: SDImageCacheType, imageURL: URL?) in

                     DispatchQueue.main.async {
                        imageView?.sd_imageIndicator = nil
                    }
                }
            )
        }
    }
}


