import PhotosUI
import SwiftUI

/// Shared form body used by both AddGearView and EditGearView to keep validation and fields consistent.
struct GearFormContent: View {
    @Binding var name: String
    @Binding var selectedCategory: SportCategory?
    @Binding var selectedLocker: LockerLocation?
    @Binding var storageLocation: String
    @Binding var lockerNumber: String
    @Binding var purchaseDate: Date
    @Binding var brand: String
    @Binding var specifications: String
    @Binding var maintenanceNotes: String
    @Binding var condition: GearCondition
    @Binding var imageData: Data?
    @Binding var photoItem: PhotosPickerItem?

    let availableLockers: [LockerLocation]
    let validationError: String?

    var body: some View {
        Form {
            if let validationError {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(AppColors.statusRepair)
                        Text(validationError)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.statusRepair)
                    }
                    .listRowBackground(AppColors.statusRepairBackground)
                }
            }

            Section("Equipment Photo") {
                HStack(spacing: 14) {
                    GearThumbnailView(
                        category: selectedCategory ?? .cricket,
                        imageData: imageData,
                        size: 72,
                        cornerRadius: 16
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(imageData == nil ? "Choose Equipment Photo" : "Change Photo", systemImage: "photo.on.rectangle.angled")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.electricBlue)
                        }

                        if imageData != nil {
                            Button("Remove Custom Photo", role: .destructive) {
                                imageData = nil
                                photoItem = nil
                            }
                            .font(.caption)
                        } else {
                            Text("Defaults to lightweight sport category thumbnail if left blank.")
                                .font(.caption2)
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Basic Details") {
                TextField("Equipment Name *", text: $name)

                Picker("Sport Category *", selection: $selectedCategory) {
                    Text("Select Sport").tag(SportCategory?.none)
                    ForEach(SportCategory.allCases) { category in
                        Label(category.displayName, systemImage: category.sfSymbol)
                            .tag(SportCategory?.some(category))
                    }
                }

                TextField("Brand Name", text: $brand)
                TextField("Model / Specifications", text: $specifications)
            }

            Section("Locker & Storage") {
                if !availableLockers.isEmpty {
                    Picker("Assign Existing Locker", selection: $selectedLocker) {
                        Text("Custom / Manual Entry").tag(LockerLocation?.none)
                        ForEach(availableLockers) { locker in
                            Text(locker.displayTitle).tag(LockerLocation?.some(locker))
                        }
                    }
                    .onChange(of: selectedLocker) { _, newLocker in
                        if let newLocker {
                            storageLocation = newLocker.name
                            lockerNumber = newLocker.lockerNumber
                        }
                    }
                }

                TextField("Storage Location *", text: $storageLocation)
                    .disabled(selectedLocker != nil)
                TextField("Locker Number *", text: $lockerNumber)
                    .disabled(selectedLocker != nil)
            }

            Section("Condition & Purchase") {
                Picker("Condition Status", selection: $condition) {
                    ForEach(GearCondition.allCases) { item in
                        Label(item.displayName, systemImage: item.sfSymbol).tag(item)
                    }
                }

                DatePicker("Purchase Date", selection: $purchaseDate, displayedComponents: .date)
            }

            Section("Maintenance Notes") {
                TextField("Inspection notes, string tension, repair history...", text: $maintenanceNotes, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }
}
