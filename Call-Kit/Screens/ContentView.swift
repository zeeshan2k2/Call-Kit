//
//  ContentView.swift
//  Call-Kit
//
//  Created by Zeeshan Waheed on 11/05/2026.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var callManager = CallManager()
    @State private var showIncoming = false
    @State private var showOutgoing = false
    
    private let demoNumber = "03001234567"
    
    var body: some View {
        NavigationView {
            VStack(spacing: 28) {
                
                headerSection
                
                statusCard
                
                actionButtons
                
                Spacer()
            }
            .padding()
            .navigationTitle("Call-Kit")
            .fullScreenCover(isPresented: $showIncoming) {
                IncomingCallView(callManager: callManager, callerName: demoNumber)
            }
            .fullScreenCover(isPresented: $showOutgoing) {
                OutgoingCallView(callManager: callManager, recipientName: demoNumber)
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "phone.connection.fill")
                .font(.system(size: 48))
                .foregroundColor(.blue)
            
            Text("CallKit Demo")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Simulate incoming and outgoing calls")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
    }
    
    // MARK: - Status Card
    
    private var statusCard: some View {
        VStack(spacing: 12) {
            HStack {
                Circle()
                    .fill(callManager.callActive ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                
                Text(callManager.callActive ? "Call Active" : "No Active Call")
                    .font(.headline)
                
                Spacer()
            }
            
            if callManager.callActive {
                HStack(spacing: 16) {
                    statusItem(
                        title: "Muted",
                        value: callManager.muted ? "Yes" : "No"
                    )
                    
                    statusItem(
                        title: "Hold",
                        value: callManager.callOnHold ? "Yes" : "No"
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private func statusItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Actions
    
    private var actionButtons: some View {
        VStack(spacing: 16) {
            Button {
                callManager.simulateIncomingCall(from: demoNumber)
                showIncoming = true
            } label: {
                actionButtonLabel(
                    title: "Simulate Incoming Call",
                    systemImage: "phone.arrow.down.left.fill"
                )
            }
            .buttonStyle(.borderedProminent)
            
            Button {
                callManager.simulateOutgoingCall(to: demoNumber)
                showOutgoing = true
            } label: {
                actionButtonLabel(
                    title: "Simulate Outgoing Call",
                    systemImage: "phone.arrow.up.right.fill"
                )
            }
            .buttonStyle(.bordered)
        }
    }
    
    private func actionButtonLabel(title: String, systemImage: String) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    ContentView()
}
