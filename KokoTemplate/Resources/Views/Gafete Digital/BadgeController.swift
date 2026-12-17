//
//  BadgeController.swift
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 23/09/25.
//  Copyright © 2025 Coppel. All rights reserved.
//


import UIKit
import FirebaseStorage

class GafeteViewController: UIViewController {


    let gafeteView = gafete()
    let defaults = UserDefaults.standard
    let keychain = KeychainHelper.shared
    let account = "usuario"
    
    let user = SimplePersistance.getUserInfo()
    private lazy var boton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "x.circle")
        button.setImage(image, for: .normal)
        button.tintColor = UIColor(named: "BanCoppel Blue")
        button.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: 60, weight: .bold), forImageIn: .normal)
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //view.backgroundColor = .white
        view.backgroundColor = UIColor(named: "fondogafete")
        view.addSubview(gafeteView)
        
        gafeteView.translatesAutoresizingMaskIntoConstraints = false
        
        gafeteView.clipsToBounds = false
        
        //view.addSubview(boton)
        
        
        NSLayoutConstraint.activate([
            gafeteView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gafeteView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            gafeteView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            gafeteView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.70),
            /*
            boton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            boton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            boton.widthAnchor.constraint(equalToConstant: 64),
            boton.heightAnchor.constraint(equalToConstant: 64)*/
        ])
        
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
            navigationController?.navigationBar.shadowImage = UIImage()
            navigationController?.navigationBar.isTranslucent = true
            navigationController?.navigationBar.backgroundColor = UIColor(named: "barrita")

            let gripBar = UIView()
            gripBar.backgroundColor = .darkGray
            gripBar.translatesAutoresizingMaskIntoConstraints = false
            gripBar.backgroundColor = UIColor(named: "barrita")
            gripBar.layer.cornerRadius = 3
            gripBar.clipsToBounds = true
            
            view.addSubview(gripBar)
            
            NSLayoutConstraint.activate([
                gripBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                
                gripBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
                
                gripBar.widthAnchor.constraint(equalToConstant: 60),
                gripBar.heightAnchor.constraint(equalToConstant: 6)
            ])
        /*
        let empresa = user?.empresa ?? 1
        ConfigManager.shared.userCompanyID = NSNumber(value: empresa)
        let nameColor = GafeteDataService.getNameColor()
        print("El color es: \(nameColor)")
        let qrStatus = GafeteDataService.getQRValidationStatus()
        print("Tiene QR: \(qrStatus)")
        
        if (qrStatus == "NO") {
            gafeteView.nombrebackVerticalMultiplier = 1.11
            
            NSLayoutConstraint.activate([
                NSLayoutConstraint(item: gafeteView.nombreback,
                                   attribute: .centerY,
                                   relatedBy: .equal,
                                   toItem: gafeteView.backBadge,
                                   attribute: .centerY,
                                   multiplier: gafeteView.nombrebackVerticalMultiplier,
                                   constant: 0
                )
            ])
        }
        
        gafeteView.labelFront.textColor = UIColor(hex: nameColor) ?? .white
        
        defaults.set(qrStatus, forKey: "qr")
        defaults.set(nameColor, forKey: "colorletra")*/
    }
    
    @objc func handleDismiss() {
        // Lógica para cerrar el GafeteViewController (ej. dismiss(animated: true))
    }
    
    @objc private func closeButtonTapped() {
            self.dismiss(animated: true, completion: nil)
        }
 
    
    @objc func configureForCompanyLocal() {
        let nombreFrenteM = user?.nombreColaborador ?? "N/A"
        let nombreFrente = nombreFrenteM.lowercased().capitalized
        let nss = user?.nss ?? "1234567890"
        let numemp = user?.cliente ?? 00000000
        let apellidoM = user?.apellidop ?? "N/A"
        let apellido = apellidoM.lowercased().capitalized
        let nombreReversa = nombreFrente + " " + apellido
        let numempStr = String(numemp)

        let empresa = user?.empresa ?? 1
        
        let frente: String
        let reverso: String
        frente = "aforecoppelfrente"
        reverso = "aforecoppelreversa"
        
        /*
        if (empresa == 1 || empresa == 39 || empresa == 40 || empresa == 41 || empresa == 42 || empresa == 43 || empresa == 44 || empresa == 47) {
            frente = "coppelfrente"
            reverso = "coppelreversa"
        } else if (empresa == 15) {
            frente = "aforecoppelfrente"
            reverso = "aforecoppelreversa"
        } else if (empresa == 16) {
            frente = "bancoppelfrente"
            reverso = "bancoppelreversa"
        } else if (empresa == 45) {
            frente = "arrendadorafrente"
            reverso = "arrendadorareversa"
        } else if (empresa == 22) {
            frente = "vadumfrente"
            reverso = "vadumreversa"
        }  else if (empresa == 46) {
            frente = "salevalefrente"
            reverso = "salevalereversa"
        }  else {
            frente = ""
            reverso = ""
        }*/
        
        gafeteView.configureLocal(name: nombreFrente, namebacks: nombreReversa, nses: nss, numempleado: numempStr, frontal: frente, reverso: reverso)
    }
    
    
    @objc func configureForCompany() {
        // 1. Preparación de Datos de Texto
        let nombreFrenteM = user?.nombreColaborador ?? "N/A"
        let nombreFrente = nombreFrenteM.lowercased().capitalized
        
        let nss = user?.nss ?? "1234567890"
        
        let numemp = user?.cliente ?? 00000000
        let numempStr = String(numemp)
        
        let apellidoM = user?.apellidop ?? "N/A"
        let apellido = apellidoM.lowercased().capitalized
        let nombreReversa = nombreFrente + " " + apellido

        let empresa = user?.empresa ?? 1
        
        ConfigManager.shared.userCompanyID = NSNumber(value: empresa)
        
        let gafeteItem = GafeteDataService.getGafeteItemForCurrentUser()
        
        
        //UserDefaults.standard.set(true, forKey: "key")
        //UserDefaults.standard.bool(forKey: "key")
        
        gafeteView.configure(
            name: nombreFrente,
            namebacks: nombreReversa,
            nses: nss,
            numempleado: numempStr,
            urlFrontal: nil,
            urlReverso: nil
        )

        guard let item = gafeteItem else {
            print("❌ GAFETE NO ENCONTRADO. Empresa ID: \(empresa). Usando placeholders.")
            return
        }
        
        let nameColor = GafeteDataService.getNameColor()
        let qrStatus = GafeteDataService.getQRValidationStatus()
                
        applyVisualSettings(qrStatus: qrStatus, nameColor: nameColor)
        
        keychain.save(nombreFrente, service: "nombreFrente", account: account)
        keychain.save(nombreReversa, service: "nombreReversa", account: account)
        keychain.save(nss, service: "nss", account: account)
        keychain.save(numempStr, service: "numemp", account: account)
        
        defaults.set(empresa, forKey: "empresa")
        defaults.set(item.storagePathFront, forKey: "gafetefrente")
        defaults.set(item.storagePathReverso, forKey: "gafetereverso")
        defaults.set(qrStatus, forKey: "qr")
        defaults.set(nameColor, forKey: "colorletra")
        
        defaults.synchronize()

        print("✅ GAFETE ENCONTRADO para Empresa ID: \(empresa)")

        if let pathFront = item.storagePathFront {
            loadImageSafe(
                storagePath: pathFront,
                targetView: gafeteView.frontLogo,
                placeholder: "bancoppelfrente",
                isFront: true
            )
        } else {
            print("⚠️ RUTA Frontal NULA")
        }

        if let pathBack = item.storagePathReverso {
            loadImageSafe(
                storagePath: pathBack,
                targetView: gafeteView.sello,
                placeholder: "bancoppelfrente",
                isFront: false
            )
        } else {
            print("⚠️ RUTA Reverso NULA")
        }
    }
    
    @objc func configureDefault ()  {
        let defaults = UserDefaults.standard
        let keychain = KeychainHelper.shared
        let account = "usuario"
        
        if let nombre = keychain.read(service: "nombreFrente", account: account),
           let nombreReversa = keychain.read(service: "nombreReversa", account: account),
           let nss = keychain.read(service: "nss", account: account),
           let numemp = keychain.read(service: "numemp", account: account),
           let qrStatus = defaults.string(forKey: "qr"),
           let nameColor = defaults.string(forKey: "colorletra"),
           let empresa = defaults.object(forKey: "empresa") as? Int{
            
            print("Cargado de datos inicial")
            print("1. " + nombre)
            print("2. " + nombreReversa)
            print("3. " + nss)
            print("4. " + numemp)
            print("5. " + qrStatus)
            print("6. " + nameColor)
            print(empresa)
            
            DispatchQueue.main.async { [weak self] in
                            guard let self = self else { return }
                            
                            
                            ConfigManager.shared.userCompanyID = NSNumber(value: empresa)
                            
                            self.gafeteView.configure(
                                name: nombre,
                                namebacks: nombreReversa,
                                nses: nss,
                                numempleado: numemp,
                                urlFrontal: nil,
                                urlReverso: nil
                            )
                            
                            self.applyVisualSettings(qrStatus: qrStatus, nameColor: nameColor)
                            
                            
                            // 1. IMAGEN FRONTAL
                            if let frontURL = GafeteOfflineManager.shared.getOfflineFileURL(isFront: true) {
                                print("📂 Cargando Frente Local: \(frontURL.path)")
                                self.gafeteView.loadSVGFromURLSD(frontURL, into: self.gafeteView.frontLogo, placeholderName: "bancoppelfrente")
                            } else {
                                self.gafeteView.frontLogo.image = UIImage(named: "bancoppelfrente")
                            }
                            
                            // 2. IMAGEN REVERSO
                            if let backURL = GafeteOfflineManager.shared.getOfflineFileURL(isFront: false) {
                                print("📂 Cargando Reverso Local: \(backURL.path)")
                                self.gafeteView.loadSVGFromURLSD(backURL, into: self.gafeteView.sello, placeholderName: "bancoppelreversa")
                            } else {
                                self.gafeteView.sello.image = UIImage(named: "bancoppelreversa")
                            }
                        }
            
            
        }
    }

    private func loadImageSafe(storagePath: String, targetView: UIImageView, placeholder: String, isFront: Bool) {
            
        //targetView.contentMode = .scaleAspectFit
        //targetView.clipsToBounds = true
        
        
        if let cachedURL = GafetePrefetcher.shared.getCachedURL(for: storagePath) {
                self.gafeteView.loadSVGFromURLSD(cachedURL, into: targetView, placeholderName: placeholder)
                self.downloadAndSaveForOffline(url: cachedURL, isFront: isFront)
                return
            }
            
            let fileRef = Storage.storage().reference().child(storagePath)
            
            fileRef.downloadURL { [weak self] (url, error) in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    if let downloadURL = url {
                        self.gafeteView.loadSVGFromURLSD(downloadURL, into: targetView, placeholderName: placeholder)
                        self.downloadAndSaveForOffline(url: downloadURL, isFront: isFront)
                    } else {
                        targetView.image = UIImage(named: placeholder)
                    }
                }
            }
        }
        
        private func downloadAndSaveForOffline(url: URL, isFront: Bool) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data {
                    GafeteOfflineManager.shared.saveGraphicData(data: data, isFront: isFront)
                }
            }.resume()
        }
    
    private func applyVisualSettings(qrStatus: String, nameColor: String) {
            if (qrStatus == "NO") {
                gafeteView.nombrebackVerticalMultiplier = 1.11
                NSLayoutConstraint.activate([
                    NSLayoutConstraint(item: gafeteView.nombreback,
                                       attribute: .centerY,
                                       relatedBy: .equal,
                                       toItem: gafeteView.backBadge,
                                       attribute: .centerY,
                                       multiplier: gafeteView.nombrebackVerticalMultiplier,
                                       constant: 0
                    )
                ])
            }
            gafeteView.labelFront.textColor = UIColor(hex: nameColor) ?? .white
        }
}


extension UIColor {
    convenience init?(hex: String) {
        var cString: String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }

        if ((cString.count) != 6) {
            return nil
        }

        var rgbValue: UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)

        self.init(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
}
