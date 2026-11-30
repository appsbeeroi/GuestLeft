import PhotosUI
import SwiftUI
import Observation

@Observable
final class PhotoPick {
    var image: UIImage?
    var showLibrary = false
    var showCamera = false
    var item: PhotosPickerItem? {
        didSet { load() }
    }

    @ObservationIgnored private var changed = false
    @ObservationIgnored private let photos = PhotoStore.shared

    init(name: String?) {
        image = PhotoStore.shared.image(named: name)
    }

    func openCamera() -> Bool {
        guard CameraPicker.isAvailable else { return false }
        SoundPlayer.shared.play(.tap)
        showCamera = true
        return true
    }

    func openLibrary() {
        SoundPlayer.shared.play(.tap)
        showLibrary = true
    }

    func take(_ picked: UIImage) {
        SoundPlayer.shared.play(.photo)
        withAnimation(.soft) {
            image = picked
        }
        changed = true
    }

    func remove() {
        SoundPlayer.shared.play(.delete)
        withAnimation(.soft) {
            image = nil
        }
        changed = true
    }

    func commit(replacing old: String?) -> String? {
        guard changed else { return old }
        photos.delete(old)
        guard let image else { return nil }
        return photos.save(image)
    }

    private func load() {
        guard let item else { return }
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self), let picked = UIImage(data: data) else { return }
            take(picked)
            self.item = nil
        }
    }
}
