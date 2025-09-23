//
//  ContentView.swift
//  LinkByIp
//
//  Created by 임재혁 on 9/22/25.
//

import SwiftUI
import WebKit

struct ContentView: View {
    @State private var ipText: String = ""
    @State private var path: [String] = []
    @State private var recents: [String] = []
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 16) {
                Text("IP 또는 URL을 입력하세요.")
                    .font(.title3)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                TextField("예: 192.168.0.10:8080 또는 http://example.com", text: $ipText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.numbersAndPunctuation)
                    .submitLabel(.go)
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .onSubmit { openIfValid() }
                
                Button(action: openIfValid) {
                    Text("열기")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(canonicalURL(from: ipText) == nil)
                
                Group {
                    if let url = canonicalURL(from: ipText) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                            Text(url.absoluteString)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        }
                        .foregroundStyle(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        } else if !ipText.isEmpty {
                            HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text("유효하지 않은 주소 형식")
                        }
                        .foregroundStyle(.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                if !recents.isEmpty {
                    List {
                        Section("최근 접속(최대 5개)") {
                            ForEach(recents, id: \.self) { item in
                                Button {
                                    if let u = canonicalURL(from: item) {
                                        recents = RecentStore.push(u.absoluteString)
                                        path.append(u.absoluteString)
                                    }else{
                                        recents = RecentStore.push("http://\(item)")
                                        path.append("http://\(item)")
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "clock.arrow.circlepath")
                                        Text(item)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    }
                                }
                            }
                            .onDelete { offsets in
                                recents = RecentStore.delete(at: offsets)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .frame(maxHeight: 260)
                }


                Spacer()
            }
            .padding(20)
            .navigationTitle("IPView")
            .onAppear{ recents = RecentStore.load() }
            .navigationDestination(for: String.self) { urlString in
                WebPageView(urlString: urlString)
            }
        }
    }
    
    // 열기 동작
    private func openIfValid() {
        guard let url = canonicalURL(from: ipText) else { return }
        
        print("open If Valid \(url)")
        DispatchQueue.main.async {
            
            recents = RecentStore.push(url.absoluteString)
            
            path.append(url.absoluteString)
        }
        
    }


    /// 사용자가 입력한 텍스트를 URL로 정규화
    /// - 허용: 1) http/https가 붙은 URL 2) "IP[:포트][/경로]" 형태 (스킴 미포함 시 http로 보정)
    private func canonicalURL(from raw: String) -> URL? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return nil }


    // 이미 스킴이 있으면 그대로 시도
    if let u = URL(string: trimmed), u.scheme != nil {
    return u
    }


    // 스킴이 없으면 http:// 붙여서 시도
    // (공백/한글/특수문자 등은 퍼센트 인코딩)
    let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.union(.urlHostAllowed).union(.urlQueryAllowed)) ?? trimmed
    return URL(string: "http://" + encoded)
    }
}

