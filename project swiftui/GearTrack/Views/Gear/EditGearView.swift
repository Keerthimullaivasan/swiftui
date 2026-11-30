import PhotosUI
import SwiftData
import SwiftUI

/// Form screen for editing an existing sports gear record.
struct EditGearView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LockerLocation.lockerNumber) private var lockers: [LockerLocation]

    let gear: SportsGear

    @State private var name: String
    @State private var selectedCategory: SportCategory?
    @State private var selectedLocker: LockerLocation?
    @State private var storageLocation: String
    @State private var lockerNumber: String
    @State private var purchaseDate: Date
    @State private var brand: String
    @State private var specifications: String
    @State private var maintenanceNotes: String
    @State private var condition: GearCondition
    @State private var imageData: Data?
    @State private var photoItem: PhotosPickerItem? = nil
    @State private var validationError: String? = nil

    private let managementService = GearManagementService()

    init(gear: SportsGear) {
        self.gear = gear
        _name = State(initialValue: gear.name)
        _selectedCategory = State(initialValue: gear.category)
        _selectedLocker = State(initialValue: gear.locker)
        _storageLocation = State(initialValue: gear.storageLocation)
        _lockerNumber = State(initialValue: gear.lockerNumber)
        _purchaseDate = State(initialValue: gear.purchaseDate)
        _brand = State(initialValue: gear.brand)
        _specifications = State(initialValue: gear.specifications)
        _maintenanceNotes = State(initialValue: gear.maintenanceNotes)
        _condition = State(initialValue: gear.condition)
        _imageData = State(initialValue: gear.imageData)
    }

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
            .navigationTitle("Edit Gear")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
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

    private func saveChanges() {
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
            try managementService.updateGear(gear, with: input, in: modelContext)
            dismiss()
        } catch {
            validationError = error.localizedDescription
        }
    }
}
