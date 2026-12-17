//
//  BadgeDecoder.swift
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 01/10/25.
//  Copyright © 2025 Coppel. All rights reserved.
//
import Foundation


struct GafeteItem: Decodable {
    let storagePathFront: String?
    let storagePathReverso: String?
    let empresas: [Int]
    let nameColor: String?
    let qr: String?

    enum CodingKeys: String, CodingKey {
        case storagePathFront = "url"
        case storagePathReverso = "url_reverso"
        case empresas
        case nameColor = "color"
        case qr = "validacion_qr"
    }
}

import Foundation
import FirebaseRemoteConfig

@objc class ConfigManager: NSObject {
    
    @objc static let shared = ConfigManager()
    
    @objc var userCompanyID: NSNumber?
    
    // 🚀 NUEVA FUNCIÓN: Solo devuelve el JSON Data del array "Gafetes"
    @objc func getGafetesDataFromFirebase() -> Data? {
        let remoteConfig = RemoteConfig.remoteConfig()
        let configKey = "configuracion_general"
        
        let configValue = remoteConfig.configValue(forKey: configKey)
        let fullJsonData = configValue.dataValue
        
        // 1. Validar que la Data exista y no sea la predeterminada
        guard configValue.source != .default, fullJsonData.count > 0 else {
            print("❌ ConfigManager: No hay datos de Remote Config disponibles para '\(configKey)'.")
            return nil
        }
        
        do {
            // 2. Deserializar todo el JSON (para poder extraer el array anidado)
            guard let configDict = try JSONSerialization.jsonObject(with: fullJsonData, options: []) as? [String: Any] else {
                print("❌ ConfigManager: El JSON completo no es un diccionario válido.")
                return nil
            }
            
            // 3. Extraer el array anidado "Gafetes"
            guard let gafetesArray = configDict["Gafetes"] else {
                print("❌ ConfigManager: La clave 'Gafetes' no se encontró en el JSON.")
                return nil
            }
            
            // 4. Volver a serializar solo el array "Gafetes" a Data.
            // 🚀 ESTO ES CLAVE: Separamos la parte del JSON que nos interesa.
            let gafetesJsonData = try JSONSerialization.data(withJSONObject: gafetesArray, options: [])
            
            return gafetesJsonData
            
        } catch {
            print("❌ ConfigManager Error de Serialización: \(error.localizedDescription)")
            return nil
        }
    }
    

}


// GafeteDataService.swift

class GafeteDataService {
    
    

    static func getGafeteItemForCurrentUser() -> GafeteItem? {
        
        // 1. Obtener el JSON Data del array "Gafetes" del Manager
        guard let jsonData = ConfigManager.shared.getGafetesDataFromFirebase() else {
            print("❌ Servicio: JSON Data nulo.")
            return nil
        }
        // 2. Obtener el ID de la empresa del usuario
        guard let companyID = ConfigManager.shared.userCompanyID?.intValue else {
            print("❌ Servicio: userCompanyID nulo.")
            return nil
        }

        do {
            // 3. Decodificación a la Struct Pura de Swift ([GafeteItem])
            let decoder = JSONDecoder()
            // La decodificación usa la nueva estructura GafeteItem con propiedades String para las rutas.
            let allGafetes = try decoder.decode([GafeteItem].self, from: jsonData)
            
            // 4. Filtrado
            let foundItem = allGafetes.first { $0.empresas.contains(companyID) }
            
            if foundItem == nil {
                print("❌ Servicio: No se encontró coincidencia para Empresa ID: \(companyID).")
            }
            // Retorna el GafeteItem (que ahora tiene las rutas de Storage como Strings)
            return foundItem
            
        } catch {
            print("❌ Servicio Error de Decodificación: \(error.localizedDescription)")
            return nil
        }
    }
    
    static func getNameColor() -> String {
            guard let item = getGafeteItemForCurrentUser(),
                  let rawColor = item.nameColor else {
                // Retorna blanco (FFFFFF) por defecto si no hay configuración
                return "FFFFFF"
            }
            
            return rawColor.replacingOccurrences(of: "#", with: "")
        }
    
    static func getQRValidationStatus() -> String {
            guard let item = getGafeteItemForCurrentUser(),
                  let qrStatus = item.qr else {
                // Retorna "NO" por defecto si el campo es nulo
                return "NO"
            }
            
            return qrStatus.uppercased()
        }
}

import UIKit

class GafeteOfflineManager {
    static let shared = GafeteOfflineManager()
    private let fileManager = FileManager.default
    
    private func getDocumentsDirectory() -> URL {
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    func saveGraphicData(data: Data, isFront: Bool) {
        let fileName = isFront ? "offline_front.dat" : "offline_back.dat"
        let fileURL = getDocumentsDirectory().appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL, options: .completeFileProtection)
            print("💾 Guardado offline: \(fileName)")
        } catch {
            print("❌ Error guardando: \(error)")
        }
    }
    
    func getOfflineFileURL(isFront: Bool) -> URL? {
        let fileName = isFront ? "offline_front.dat" : "offline_back.dat"
        let fileURL = getDocumentsDirectory().appendingPathComponent(fileName)
        
        if fileManager.fileExists(atPath: fileURL.path) {
            return fileURL
        }
        return nil
    }
}
