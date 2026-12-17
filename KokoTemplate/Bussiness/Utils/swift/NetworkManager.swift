import AFNetworking

class NetworkServicesManager {
    static func makePostRequest(url: String,headers:[String: String], parameters: Any?, completionHandler: @escaping ([String: Any]?, Error?) -> Void) {
    
        // Inicializa un AFHTTPSessionManager
        let manager = AFHTTPSessionManager()
        // Configura el serializador de solicitud para manejar JSON
        manager.requestSerializer = AFJSONRequestSerializer()
        // Configura el serializador de respuesta para manejar JSON
        manager.responseSerializer = AFJSONResponseSerializer()
        do {
            // Realiza la solicitud POST
            try manager.post(url, parameters: parameters, headers: headers, progress: nil,
                             success: { (operation, responseObject) in
                                 if let response = responseObject as? [String: Any] {
                                     print("Respuesta: \(response)")
                                     completionHandler(response, nil)
                                 }
                             },
                             failure: { (operation, error) in
                                 // Maneja el error
                                 print("Error: \(error.localizedDescription)")
                                 completionHandler(nil, error)
                             })
        } catch {
            // Maneja el error
            print("Error: \(error.localizedDescription)")
            completionHandler(nil, error)
        }
    }
    
    static func makePostRequest2(urlstr: String, parameters: [String:Any], completionHandler: @escaping ([String: Any]?, Error?) -> Void) {
        let url = URL(string: urlstr)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: [])
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Authorization", forHTTPHeaderField: SimplePersistance.getUserInfo().token)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                completionHandler(nil, error)
                return
            }
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                print("Error: Invalid response")
                completionHandler(nil, error)
                return
            }
            if let data = data,
               let  json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                print("Response: \(json)")
                completionHandler(json, nil)
            }
        }
        task.resume()

    }
    
}
