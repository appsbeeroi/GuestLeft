import PhotosUI
import SwiftUI

struct DishEditorView: View {
    @State private var model: DishEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(dishID: UUID?) {
        _model = State(initialValue: DishEditorViewModel(dishID: dishID))
    }

    var body: some View {
        EditorShell(title: model.title, backdrop: .bgTable, onClose: { dismiss() }) {
            photoBlock
            FieldBox(title: "Dish", prompt: "Roast potatoes", text: $model.name)
            courseBlock
            placeBlock
            portionsBlock
            dateBlock
            FieldBox(title: "Note", prompt: "Which bowl, which shelf", text: $model.note, isMultiline: true)
        } footer: {
            CandyButton(title: model.saveTitle, icon: .markCheck, kind: .gold) {
                model.save()
            }
        }
        .photosPicker(isPresented: $model.photo.showLibrary, selection: $model.photo.item, matching: .images)
        .fullScreenCover(isPresented: $model.photo.showCamera) {
            CameraPicker { model.photo.take($0) }
                .ignoresSafeArea()
        }
        .notice($model.notice)
        .onChange(of: model.didFinish) { _, done in
            if done { dismiss() }
        }
    }

    private var photoBlock: some View {
        PhotoSlot(photo: model.photo.image, onCamera: model.camera, onLibrary: model.photo.openLibrary, onRemove: model.photo.remove)
    }

    private var courseBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Served as")
            FlowLayout {
                ForEach(Course.allCases) { course in
                    ChipButton(title: course.title, isOn: model.course == course, tint: .grape) {
                        model.pickCourse(course)
                    }
                }
            }
        }
    }

    private var placeBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Kept in")
            FlowLayout {
                ForEach(Place.allCases) { place in
                    ChipButton(title: place.title, icon: place.icon, isOn: model.place == place, tint: .frost) {
                        model.pickPlace(place)
                    }
                }
            }
        }
    }

    private var portionsBlock: some View {
        VStack(spacing: 10) {
            CountStepper(title: "Cooked", caption: model.cookedCaption, value: $model.cooked, range: model.cookedRange, tint: .gold, onLimit: model.limitReached)
            CountStepper(title: "Still home", caption: model.homeCaption, value: $model.home, range: model.homeRange, onLimit: model.limitReached)
        }
    }

    private var dateBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(.markCalendar)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .foregroundStyle(Color.gold)
                SectionTitle(title: "Keep until", detail: model.keepUntil.longDay)
            }
            DayStrip(selection: $model.keepUntil, start: model.stripStart, count: 34)
                .padding(.horizontal, -Metric.gutter)
        }
    }
}
