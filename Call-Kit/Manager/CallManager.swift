//
//  CallManager.swift
//  Call-Kit
//
//  Created by Zeeshan Waheed on 12/05/2026.
//

import CallKit
import AVFoundation
import Combine

// CallManager is the single source of truth for all CallKit interactions.
// It owns the CXProvider and CXCallController and exposes methods
// that your views will call to simulate different call scenarios.

class CallManager: NSObject, ObservableObject {
    
    // MARK: - Properties
    
    // CXProvider is the bridge between your app and the system call UI.
    // It must be kept alive for the entire app lifetime.
    private let provider: CXProvider
    
    // CXCallController is used to request call actions (start, end, mute etc.)
    // from the user's side — i.e. when the user initiates something.
    private let callController: CXCallController
    
    // Tracks the UUID of the current active call.
    // Every call in CallKit is identified by a UUID.
    private(set) var currentCallUUID: UUID?
    
    // Published so your SwiftUI views can react to call state changes.
    @Published var callActive: Bool = false
    @Published var callOnHold: Bool = false
    @Published var muted: Bool = false
    
    // MARK: - Init
    
    override init() {
        // CXProviderConfiguration describes your app to the system.
        // This is what the system call UI uses to display your app's name and icon.
        let configuration = CXProviderConfiguration()
        configuration.maximumCallGroups = 1
        configuration.maximumCallsPerCallGroup = 1
        configuration.supportsVideo = false
        
        // Only phone number handle types for now.
        configuration.supportedHandleTypes = [.phoneNumber]
        
        self.provider = CXProvider(configuration: configuration)
        self.callController = CXCallController()
        
        super.init()
        
        // Set self as the delegate so we receive call lifecycle events.
        // Passing nil for queue means callbacks come on the main queue.
        provider.setDelegate(self, queue: nil)
    }
    
    // MARK: - Incoming Call Simulation
    
    // Call this from your view to simulate an incoming call.
    // This is what a real app would call when a VoIP push notification arrives.
    func simulateIncomingCall(from caller: String) {
        let callUUID = UUID()
        currentCallUUID = callUUID
        
        // CXCallUpdate carries the metadata shown in the system call UI —
        // caller name, handle (phone number), whether it has video etc.
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .phoneNumber, value: caller)
        update.localizedCallerName = caller
        update.hasVideo = false
        
        // Report the incoming call to the system.
        // If this succeeds, iOS will display the full-screen call UI.
        provider.reportNewIncomingCall(with: callUUID, update: update) { error in
            if let error = error {
                print("Failed to report incoming call: \(error.localizedDescription)")
            } else {
                print("Incoming call reported successfully for: \(caller)")
            }
        }
    }
    
    // MARK: - Outgoing Call Simulation
    
    // Call this from your view to simulate starting an outgoing call.
    // CXStartCallAction goes through CXCallController — not CXProvider —
    // because it is a user-initiated action, not a system event.
//    func simulateOutgoingCall(to recipient: String) {
//        let callUUID = UUID()
//        currentCallUUID = callUUID
//        
//        let handle = CXHandle(type: .phoneNumber, value: recipient)
//        let startCallAction = CXStartCallAction(call: callUUID, handle: handle)
//        startCallAction.isVideo = false
//        
//        // A CXTransaction wraps one or more actions to be performed together.
//        let transaction = CXTransaction(action: startCallAction)
//        
//        callController.request(transaction) { error in
//            if let error = error {
//                print("Failed to start outgoing call: \(error.localizedDescription)")
//            } else {
//                print("Outgoing call started to: \(recipient)")
//            }
//        }
//    }
    
    
    func simulateOutgoingCall(to recipient: String) {
        let callUUID = UUID()
        currentCallUUID = callUUID
        
        // On simulator CXCallController doesn't work
        // so we just update state directly
        DispatchQueue.main.async {
            self.callActive = true
        }
        
        print("Outgoing call started to: \(recipient)")
    }
    
    // MARK: - End Call
    
    // Ends the current active call regardless of direction.
    func endCall() {
        guard let uuid = currentCallUUID else {
            print("No active call to end")
            return
        }
        
        let endCallAction = CXEndCallAction(call: uuid)
        let transaction = CXTransaction(action: endCallAction)
        
        callController.request(transaction) { error in
            if let error = error {
                print("Failed to end call: \(error.localizedDescription)")
            } else {
                print("Call ended")
            }
        }
    }
    
    // MARK: - Mute
    
    // Toggles mute on the current call.
    func toggleMute() {
        guard let uuid = currentCallUUID else { return }
        
        let muteAction = CXSetMutedCallAction(call: uuid, muted: !muted)
        let transaction = CXTransaction(action: muteAction)
        
        callController.request(transaction) { error in
            if let error = error {
                print("Failed to toggle mute: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Hold
    
    // Toggles hold on the current call.
    func toggleHold() {
        guard let uuid = currentCallUUID else { return }
        
        let holdAction = CXSetHeldCallAction(call: uuid, onHold: !callOnHold)
        let transaction = CXTransaction(action: holdAction)
        
        callController.request(transaction) { error in
            if let error = error {
                print("Failed to toggle hold: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - CXProviderDelegate

// This extension handles all the events the system sends back to your app.
// When the user taps answer, decline, end etc. on the system UI,
// these delegate methods are what gets called.

extension CallManager: CXProviderDelegate {
    
    // Called when the provider is reset — e.g. when the system
    // needs to reclaim resources. Clean up any active calls here.
    func providerDidReset(_ provider: CXProvider) {
        print("Provider did reset — cleaning up")
        currentCallUUID = nil
        callActive = false
        callOnHold = false
        muted = false
    }
    
    // Called when the user taps the Answer button on the system call UI.
    // This is where you start your actual audio connection.
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        print("User answered the call")
        
        // Configure the audio session before fulfilling the action.
        configureAudioSession()
        
        callActive = true
        
        // You must call fulfill() to tell the system the action succeeded.
        // Failing to call this will cause the call to time out.
        action.fulfill()
    }
    
    // Called when the call is ended — either by the user tapping End
    // or by your app calling endCall().
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        print("Call ended")
        
        currentCallUUID = nil
        callActive = false
        callOnHold = false
        muted = false
        
        action.fulfill()
    }
    
    // Called when the user taps the Decline button on the system call UI.
    // Decline is actually represented as an end action on an unanswered call.
    
    // Called when the user or app mutes the call.
    func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
        print("Mute toggled: \(action.isMuted)")
        muted = action.isMuted
        action.fulfill()
    }
    
    // Called when the user or app puts the call on hold.
    func provider(_ provider: CXProvider, perform action: CXSetHeldCallAction) {
        print("Hold toggled: \(action.isOnHold)")
        callOnHold = action.isOnHold
        action.fulfill()
    }
    
    // Called when the outgoing call is connected on the remote end.
    // This is where you'd update your UI to show the call is live.
    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        print("Outgoing call started")
        configureAudioSession()
        callActive = true
        action.fulfill()
        
        // Report to the system that the outgoing call is now connected.
        provider.reportOutgoingCall(with: action.callUUID, connectedAt: nil)
    }
    
    // Called when the system audio session is activated for this call.
    // This is the correct place to start audio — not before this point.
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        print("Audio session activated — safe to start audio now")
    }
    
    // Called when the system deactivates the audio session.
    // Stop any audio playback or recording here.
    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        print("Audio session deactivated — stop all audio")
    }
    
    // MARK: - Audio Session Configuration
    
    // Sets up AVAudioSession for a VoIP call.
    // The .voiceChat mode optimizes the session for two-way voice communication.
    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .voiceChat)
            print("Audio session configured")
        } catch {
            print("Failed to configure audio session: \(error.localizedDescription)")
        }
    }
}
