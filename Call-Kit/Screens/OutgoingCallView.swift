//
//  OutgoingCallView.swift
//  Call-Kit
//
//  Created by Zeeshan Waheed on 12/05/2026.
//

import SwiftUI

struct OutgoingCallView: View {
    
    @ObservedObject var callManager: CallManager
    let recipientName: String
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Call Timer
    
    @State private var duration: Int = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 32) {
            
            Spacer()
            
            recipientSection
            
            callInfoSection
            
            controlButtons
            
            endCallButton
            
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
        .onChange(of: callManager.callActive) { active in
            if !active {
                dismiss()
            }
        }
    }
    
    // MARK: - Recipient
    
    private var recipientSection: some View {
        VStack(spacing: 16) {
            
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundColor(.secondary)
            
            VStack(spacing: 6) {
                Text(recipientName)
                    .font(.largeTitle)
                    .fontWeight(.semibold)
                
                Text(callManager.callActive ? formattedDuration() : "Calling...")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Call Info
    
    private var callInfoSection: some View {
        HStack(spacing: 16) {
            
            infoCard(
                title: "Muted",
                value: callManager.muted ? "Yes" : "No"
            )
            
            infoCard(
                title: "On Hold",
                value: callManager.callOnHold ? "Yes" : "No"
            )
        }
    }
    
    private func infoCard(title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    // MARK: - Controls
    
    private var controlButtons: some View {
        HStack(spacing: 40) {
            
            // Mute
            
            VStack(spacing: 10) {
                Button {
                    callManager.toggleMute()
                } label: {
                    Image(systemName: callManager.muted ? "mic.slash.fill" : "mic.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                        .frame(width: 70, height: 70)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(Circle())
                }
                
                Text(callManager.muted ? "Unmute" : "Mute")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Hold
            
            VStack(spacing: 10) {
                Button {
                    callManager.toggleHold()
                } label: {
                    Image(systemName: callManager.callOnHold ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                        .frame(width: 70, height: 70)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(Circle())
                }
                
                Text(callManager.callOnHold ? "Resume" : "Hold")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - End Call
    
    private var endCallButton: some View {
        VStack(spacing: 10) {
            Button {
                callManager.endCall()
                dismiss()
            } label: {
                Image(systemName: "phone.down.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(Color.red)
                    .clipShape(Circle())
            }
            
            Text("End Call")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
        .padding(.bottom, 30)
    }
    
    // MARK: - Timer
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if callManager.callActive && !callManager.callOnHold {
                duration += 1
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        duration = 0
    }
    
    // MARK: - Duration Formatting
    
    private func formattedDuration() -> String {
        let minutes = duration / 60
        let seconds = duration % 60
        
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
