//
//  GafetePrecarga.swift
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 06/10/25.
//  Copyright © 2025 Coppel. All rights reserved.
//

import Foundation
import UIKit
import FirebaseStorage
import SDWebImage

@objc class GafetePrefetcher: NSObject {
    
    @objc static let shared = GafetePrefetcher()
    
    // Diccionario para guardar: "ruta/en/storage" -> "https://firebasestorage..."
    private var urlCache: [String: URL] = [:]
    
    @objc func prefetchGafeteImages() {
        guard let item = GafeteDataService.getGafeteItemForCurrentUser() else { return }
        
        if let pathFront = item.storagePathFront {
            resolveAndCache(storagePath: pathFront)
        }
        
        if let pathBack = item.storagePathReverso {
            resolveAndCache(storagePath: pathBack)
        }
    }
    
    // Método para que la vista recupere la URL instantáneamente si ya existe
    func getCachedURL(for storagePath: String) -> URL? {
        return urlCache[storagePath]
    }
    
    private func resolveAndCache(storagePath: String) {
        let fileRef = Storage.storage().reference().child(storagePath)
        
        // 1. Obtener URL (Esto es lo lento que queremos hacer solo una vez)
        fileRef.downloadURL { [weak self] (url, error) in
            guard let self = self, let downloadURL = url, error == nil else {
                print("❌ Prefetcher: Error URL para \(storagePath)")
                return
            }
            
            // 2. Guardar la URL en memoria para uso futuro inmediato
            self.urlCache[storagePath] = downloadURL
            
            // 3. Descargar y Cachear la imagen real (Bitmap)
            SDWebImageManager.shared.loadImage(
                with: downloadURL,
                options: [.highPriority, .continueInBackground],
                progress: nil
            ) { (image, data, error, cacheType, finished, url) in
                if let renderedImage = image, finished, let urlString = url?.absoluteString {
                    // Forzar guardado en memoria y disco
                    SDImageCache.shared.store(renderedImage, forKey: urlString, toDisk: true)
                    print("✅ Prefetcher: Imagen lista para: \(storagePath)")
                }
            }
        }
    }
}
