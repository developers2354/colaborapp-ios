//
//  WelcomeSettings.swift
//  Welcome
//
//  Created by Marko Čančar on 9/26/20.
//  Copyright © 2020 Incode. All rights reserved.
//

import UIKit
import Foundation
import IncdOnboarding

public enum WelcomeMode: String, CaseIterable {
  case onboarding
  case login
  
  public init?(rawValue: String?) {
    guard let rawValue = rawValue else {
      return nil
    }
    
    self.init(rawValue: rawValue)
  }

  var name: String {
    switch self {
    case .onboarding:
      return "Onboarding"
    case .login:
      return "Login"
    }
  }
}

class WelcomeSettings {
  
  static let shared = WelcomeSettings()
  
  fileprivate let key_welcomeMode = "welcomeMode"
  
  fileprivate let key_isEnrolled = "isEnrolled"
  fileprivate let key_name = "name"
  fileprivate let key_currentAPIKey = "currentAPIKey"
  fileprivate let key_currentCustomerId = "currentCustomerId"
  fileprivate let key_regionCode = "regionCode"
  fileprivate let key_wDefaultsLoaded = "wDefaultsLoaded"

  fileprivate let ud = UserDefaults.standard
  
  var regions: [OmniRegion] = []

  var isEnrolled: Bool {
    set { ud.set(newValue, forKey: key_isEnrolled) }
    get { return ud.bool(forKey: key_isEnrolled) }
  }
  
  var name: String? {
    set { ud.set(newValue, forKey: key_name) }
    get { return ud.string(forKey: key_name) }
  }
  
  var currentAPIKey: String? {
    set { ud.set(newValue, forKey: key_currentAPIKey) }
    get { return ud.string(forKey: key_currentAPIKey) }
  }
  
  var regionCode: String? {
    set { ud.set(newValue, forKey: key_regionCode) }
    get { return ud.string(forKey: key_regionCode) }
  }
  
  var currentCustomerId: String? {
    get { ud.string(forKey: key_currentCustomerId) }
    set { ud.set(newValue, forKey: key_currentCustomerId) }
  }
  
  var welcomeMode: WelcomeMode? {
    set { ud.set(newValue?.rawValue, forKey: key_welcomeMode) }
    get { WelcomeMode(rawValue: ud.string(forKey: key_welcomeMode)) }
  }

  var region: OmniRegion? {
    if let regionCode = WelcomeSettings.shared.regionCode,
      let region = WelcomeSettings.shared.regions.first(where: {$0.code == regionCode}) {
      return region
    }
    return nil
  }
  
  fileprivate init() {
    let defaultsLoaded = ud.bool(forKey: key_wDefaultsLoaded)
    if !defaultsLoaded {
      loadDefaults()
      ud.set(true, forKey: key_wDefaultsLoaded)
    }
  }
  
  public func reset() {
    isEnrolled = false
    currentCustomerId = nil
    name = nil
    welcomeMode = .onboarding
  }
  
  public func loadDefaults() {
    isEnrolled = false
    name = nil
    currentCustomerId = nil
    regionCode = Environment.current.environmentConfig.defaultRegionCode
    welcomeMode = .onboarding
  }
  
  public func loadOmniRegions(completion: @escaping (Bool) -> ()) {
    IncdOnboardingManager.shared.getRegions { (response, error) in
      if let regions = response {
        self.regions = regions
        completion(true)
      }
      completion(false)
    }
  }
  
}
