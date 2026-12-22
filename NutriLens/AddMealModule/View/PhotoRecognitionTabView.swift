//
//  PhotoRecognitionTabView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI
import PhotosUI

struct PhotoRecognitionTabView: View {
    
    let onConfirmProduct: (FoodProduct) -> Void
    let onManualSearchTap: () -> Void
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var showSystemCamera = false
    
    @State private var isAnalyzing = false
    @State private var candidates: [RecognizedFoodCandidate] = []
    @State private var selectedCandidate: RecognizedFoodCandidate?
    
    var body: some View {
        ZStack {
            if let image = capturedImage, !candidates.isEmpty {
                recognitionResultView(image: image)
            } else {
                cameraCapturePlaceholderView
            }
            
            if isAnalyzing {
                ZStack {
                    Color.black.opacity(0.6)
                    VStack(spacing: 12) {
                        ProgressView().tint(.white).scaleEffect(1.2)
                        Text("Распознаём блюдо...")
                            .font(.appSemiBold(of: 14))
                            .foregroundStyle(.white)
                    }
                    .padding(24)
                    .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 18))
                }
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal, 16)
            }
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await analyzeImage(uiImage)
                }
            }
        }
        .fullScreenCover(isPresented: $showSystemCamera) {
            SystemImagePicker(sourceType: .camera) { image in
                Task { await analyzeImage(image) }
            }
            .ignoresSafeArea()
        }
    }
    
    private var cameraCapturePlaceholderView: some View {
        ZStack {
            Color.black
            
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(.white.opacity(0.6))
                Text("Сфотографируйте блюдо или выберите фото из галереи")
                    .font(.appMedium(of: 14))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                Spacer()
                
                HStack(spacing: 36) {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                            .background(.white.opacity(0.18), in: Circle())
                    }
                    
                    Button {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showSystemCamera = true
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .stroke(.white, lineWidth: 3)
                                .frame(width: 72, height: 72)
                            Circle()
                                .fill(.white)
                                .frame(width: 60, height: 60)
                        }
                    }
                    .buttonStyle(.plain)
                    Color.clear.frame(width: 50, height: 50)
                }
                .padding(.bottom, 28)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
    
    private func recognitionResultView(image: UIImage) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 190)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    
                    Button {
                        capturedImage = nil
                        candidates = []
                        selectedCandidate = nil
                    } label: {
                        Text("Переснять")
                            .font(.appSemiBold(of: 12))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.6), in: Capsule())
                    }
                    .padding(12)
                }
                Text("Что на фото?")
                    .font(.displayBold(of: 20))
                    .foregroundStyle(.textPrimary)
                
                VStack(spacing: 10) {
                    ForEach(candidates) { candidate in
                        let isSelected = selectedCandidate?.id == candidate.id
                        Button {
                            selectedCandidate = candidate
                        } label: {
                            HStack {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundStyle(isSelected ? Color(.brandPrimary) : .textTertiary)
                                Text(candidate.name)
                                    .font(.appBold(of: 15))
                                    .foregroundStyle(.textPrimary)
                                
                                Spacer()
                                
                                Text("\(candidate.confidencePercent)%")
                                    .font(.appBold(of: 14))
                                    .foregroundStyle(isSelected ? Color(.brandPrimary) : .textSecondary)
                                    .monospacedDigit()
                            }
                            .padding(14)
                            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(isSelected ? Color(.brandPrimary) : Color.clear, lineWidth: 1.5)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                Button(action: onManualSearchTap) {
                    Text("Нет в списке — найти вручную")
                        .font(.appSemiBold(of: 14))
                        .foregroundStyle(.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                
                if let chosen = selectedCandidate {
                    Button {
                        onConfirmProduct(chosen.suggestedProduct)
                    } label: {
                        Text("Подтвердить «\(chosen.name)»")
                            .font(.appBold(of: 16))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color(.brandPrimary), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }
    
    private func analyzeImage(_ image: UIImage) async {
        capturedImage = image
        isAnalyzing = true
        let results = await FoodRecognitionService.shared.recognizeFood(from: image)
        candidates = results
        selectedCandidate = results.first
        isAnalyzing = false
    }
}

private struct SystemImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let onImagePicked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: SystemImagePicker
        init(_ parent: SystemImagePicker) { self.parent = parent }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.onImagePicked(img)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

