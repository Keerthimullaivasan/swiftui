import PhotosUI
import SwiftData
import SwiftUI

/// Form screen for adding a new sports equipment item to persistent storage.
struct AddGearView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LockerLocation.lockerNumber) private var lockers: [LockerLocation]

    @State private var name: String = ""
    @State private var selectedCategory: SportCategory? = nil
    @State private var selectedLocker: LockerLocation? = nil
    @State private var storageLocation: String = ""
    @State private var lockerNumber: String = ""
    @State private var purchaseDate: Date = Date()
    @State private var brand: String = ""
    @State private var specifications: String = ""
    @State private var maintenanceNotes: String = ""
    @State private var condition: GearCondition = .ready
    @State private var imageData: Data? = nil
    @State private var photoItem: PhotosPickerItem? = nil

    @State private var validationError: String? = nil
    private let managementService = GearManagementService()

    var body: some View {
        NavigationStack {
            GearFormContent(
                name: $name,
                selectedCategory: $selectedCategory,
                selectedLocker: $selectedLocker,
                storageLocation: $storageLocation,
                lockerNumber: $lockerNumber,
                purchaseDate: $purchaseDate,
                brand: $brand,
                specifications: $specifications,
                maintenanceNotes: $maintenanceNotes,
                condition: $condition,
                imageData: $imageData,
                photoItem: $photoItem,
                availableLockers: lockers,
                validationError: validationError
            )
            .navigationTitle("Add Sports Gear")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveGear() }
                        .fontWeight(.semibold)
                }
            }
            .onChange(of: photoItem) { _, newItem in
                loadPhoto(from: newItem)
            }
        }
    }

    private func loadPhoto(from item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self) {
                let compressed = StorageService.shared.compressImageData(data) ?? data
                await MainActor.run {
                    imageData = compressed
                }
            }
        }
    }

    private func saveGear() {
        validationError = nil
        let input = GearFormInput(
            name: name,
            category: selectedCategory,
            storageLocation: storageLocation,
            lockerNumber: lockerNumber,
            purchaseDate: purchaseDate,
            brand: brand,
            specifications: specifications,
            maintenanceNotes: maintenanceNotes,
            condition: condition,
            imageData: imageData,
            selectedLocker: selectedLocker
        )

        do {
            try managementService.addGear(input, in: modelContext)
            dismiss()
        } catch {
            validationError = error.localizedDescription
        }
    }
}
