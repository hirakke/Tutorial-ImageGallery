//
//  PhotoPicker.swift
//  Tutorial-ImageGallery
//
//  Created by Keiju Hiramoto on 2026/02/10.
//

import SwiftUI
import PhotosUI

struct PhotoPicker: UIViewControllerRepresentable {
    @EnvironmentObject var dataModel: DataModel
    
    @Environment(\.dismiss) var dismiss
    
    /// この struct が表す UIViewController（= PHPickerViewController）を生成します。
    func makeUIViewController(context: UIViewControllerRepresentableContext<PhotoPicker>) -> PHPickerViewController {
        
        // Picker の設定を作成する
        var configuration = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        // 画像だけを選択対象にする（動画などは表示しない）
        configuration.filter = .images
        // 可能なら変換（トランスコード）せず、元の形式のまま取り出す
        configuration.preferredAssetRepresentationMode = .current

        let photoPickerViewController = PHPickerViewController(configuration: configuration)
        // 選択完了/キャンセル時の通知を受け取る（Coordinator）を設定する
        photoPickerViewController.delegate = context.coordinator
        return photoPickerViewController
    }
    
    /// Picker と SwiftUI の橋渡し役（Coordinator）を生成します。
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    /// 表示中の Picker を更新するときに呼ばれます（今回は更新する内容なし）。
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: UIViewControllerRepresentableContext<PhotoPicker>) {
        // 今回は表示中に設定を変える必要がない何もしない
    }
}

class Coordinator: NSObject, UINavigationControllerDelegate, PHPickerViewControllerDelegate {
    let parent: PhotoPicker
    
    /// 画像が選択されたとき、またはキャンセルされたときに呼ばれる
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        
        // 表示している Picker を閉じる
        self.parent.dismiss()
        
        // 先頭の1件だけ使う。そもそも何も選ばれていなかったかあ画像ではない場合は終了
        guard
            let result = results.first,
            result.itemProvider.hasItemConformingToTypeIdentifier(UTType.image.identifier)
        else { return }
        
        // 選択した画像を「ファイル」として読み込む
        // ここで得られるURLは一時ファイルなので、あとでDocuments フォルダにコピーして保存する
        result.itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, error in
            if let error = error {
                print("ファイル読み込みに失敗: \(error.localizedDescription)")
            } else if let url = url {
                // 一時ファイルをアプリの Documents フォルダにコピーして、永続的に保存する
                if let savedUrl = FileManager.default.copyItemToDocumentDirectory(from: url) {
                    // 保存できた画像を DataModel に追加する（UI更新があるのでメインスレッドで）
                    Task { @MainActor [dataModel = self.parent.dataModel] in
                        withAnimation {
                            let item = Item(url: savedUrl)
                            dataModel.addItem(item)
                        }
                    }
                }
            }
        }
    }
    
    init(_ parent: PhotoPicker) {
        self.parent = parent
    }
}
