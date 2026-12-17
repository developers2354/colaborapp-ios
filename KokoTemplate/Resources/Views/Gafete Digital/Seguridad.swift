//
//  Seguridad.swift
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 03/10/25.
//  Copyright © 2025 Coppel. All rights reserved.
//


import UIKit

@objc extension UIWindow {
    
    private static var secureField: UITextField?
        
        @objc func makeSecure() {
            guard UIWindow.secureField == nil else { return }

            let field = UITextField()
            field.isSecureTextEntry = true
            UIWindow.secureField = field
            
            guard let superlayer = self.layer.superlayer else { return }
            
            field.layer.frame = self.bounds
            superlayer.addSublayer(field.layer)

            field.layer.sublayers?.first?.addSublayer(self.layer)
        }
}

import Security
import Foundation

class KeychainHelper {
    
    static let shared = KeychainHelper()
    
    // Guardar String
    func save(_ value: String, service: String, account: String) {
        let data = Data(value.utf8)
        
        // Crear consulta
        let query = [
            kSecValueData: data,
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ] as CFDictionary
        
        // Borrar si ya existe para sobrescribir
        SecItemDelete(query)
        
        // Agregar al llavero
        SecItemAdd(query, nil)
    }
    
    // Leer String
    func read(service: String, account: String) -> String? {
        let query = [
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecClass: kSecClassGenericPassword,
            kSecReturnData: true
        ] as CFDictionary
        
        var result: AnyObject?
        SecItemCopyMatching(query, &result)
        
        if let data = result as? Data {
            return String(data: data, encoding: .utf8)
        }
        
        return nil
    }
    
    // Borrar (Útil para cerrar sesión)
    func delete(service: String, account: String) {
        let query = [
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecClass: kSecClassGenericPassword
        ] as CFDictionary
        
        SecItemDelete(query)
    }
}
