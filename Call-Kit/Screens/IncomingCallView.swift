//
//  IncomingCallView.swift
//  Call-Kit
//
//  Created by Zeeshan Waheed on 12/05/2026.
//

import SwiftUI

struct IncomingCallView: View {
    
    @ObservedObject var callManager: CallManager
    let callerName: String
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 32) {
            
            Spacer()
            
            callerSection
            
            callStatusSection
            
            Spacer()
            
            actionButtons
            
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .onChange(of: callManager.callActive) { active in
            if active {
                dismiss()
            }
        }
    }
    
    // MARK: - Caller Section
    
    private var callerSection: some View {
        VStack(spacing: 16) {
            
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundColor(.secondary)
            
            VStack(spacing: 6) {
                Text(callerName)
                    .font(.largeTitle)
                    .fontWeight(.semibold)
                
                Text("Incoming Call")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Status
    
    private var callStatusSection: some View {
        VStack(spacing: 10) {
            
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 10, height: 10)
                
                Text("Waiting for response...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    // MARK: - Actions
    
    private var actionButtons: some View {
        HStack(spacing: 60) {
            
            // Decline
            
            VStack(spacing: 10) {
                Button {
                    callManager.endCall()
                    dismiss()
                } label: {
                    Image(systemName: "phone.down.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 74, height: 74)
                        .background(Color.red)
                        .clipShape(Circle())
                }
                
                Text("Decline")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Answer
            
            VStack(spacing: 10) {
                Button {
                    // Simulator-friendly answer flow
                    callManager.callActive = true
                    dismiss()
                } label: {
                    Image(systemName: "phone.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 74, height: 74)
                        .background(Color.green)
                        .clipShape(Circle())
                }
                
                Text("Answer")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.bottom, 40)
    }
}
