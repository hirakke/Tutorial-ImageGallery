//
//  FileManagerExtensions.swift
//  Tutorial-ImageGallery
//
//  Created by Keiju Hiramoto on 2026/02/10.
//


import Foundation

// FileManager（ファイル操作を担当するクラス）に便利メソッドを追加する拡張
extension FileManager {
    /// Documents（書類）ディレクトリのURLを返す
    /// - アプリがユーザー作成データ（画像など）を保存する代表的な場所
    /// - 取得できない場合は nil
    var documentDirectory: URL? {
        // ユーザー領域（userDomainMask）のDocumentsディレクトリを取得し、先頭（通常1つ）を返す
        return self.urls(for: .documentDirectory, in: .userDomainMask).first
    }
    
    /// 指定されたファイルURLを、Documentsディレクトリ内に同名でコピーする
    ///
    /// - parameter sourceURL: コピー元のファイルURL
    /// - returns:
    ///   - コピー先（または既に存在している）Documents内のURL
    ///   - 失敗したら nil
    func copyItemToDocumentDirectory(from sourceURL: URL) -> URL? {
        // Documentsディレクトリが取れなければ終了
        guard let documentDirectory = documentDirectory else { return nil }
        
        // コピー元ファイル名（"photo.jpg"等）を取り出す
        let fileName = sourceURL.lastPathComponent
        
        // Documents/ファイル名 のコピー先URLを作成
        let destinationURL = documentDirectory.appendingPathComponent(fileName)
        
        // すでに同名ファイルがDocumentsに存在するかチェック
        if self.fileExists(atPath: destinationURL.path) {
            // 既に存在するなら、新たにコピーせずそのURLを返す
            return destinationURL
        } else {
            // 存在しないならコピーを試みる
            do {
                try self.copyItem(at: sourceURL, to: destinationURL)
                return destinationURL
            } catch let error {
                // コピーに失敗した場合のログ出力
                print("Unable to copy file: \(error.localizedDescription)")
            }
        }
        // 何かしらの理由でコピーできなかった
        return nil
    }
    
    /// Documentsディレクトリ内に同名ファイルがあれば削除する
    ///
    /// - parameter url: 削除したいファイルのURL（元の場所がどこでも、名前を見てDocuments側を探す設計）
    func removeItemFromDocumentDirectory(url: URL) {
        // Documentsディレクトリが取れなければ終了
        guard let documentDirectory = documentDirectory else { return }
        
        // 削除対象のファイル名（例: "photo.jpg"）を取り出す
        let fileName = url.lastPathComponent
        
        // Documents/ファイル名 のURLを作る（Documents内にあるはずの場所）
        let fileUrl = documentDirectory.appendingPathComponent(fileName)
        
        // Documents内に同名ファイルが存在するか確認
        if self.fileExists(atPath: fileUrl.path) {
            do {
                // 注意：ここは `url` を消している（引数のURLを削除している）
                // 本来Documents内のファイルを確実に消すなら `fileUrl` を指定するのが安全
                try self.removeItem(at: url)
            } catch let error {
                // 削除に失敗した場合のログ出力
                print("Unable to remove file: \(error.localizedDescription)")
            }
        }
    }
    
    /// 指定したディレクトリURLの中身（ファイル/フォルダ）をURL配列として返す
    /// - ディレクトリでない場合は空配列
    func getContentsOfDirectory(_ url: URL) -> [URL] {
        var isDirectory: ObjCBool = false
        
        // 指定されたURLが存在し、かつディレクトリであることを確認
        // - fileExists(atPath:isDirectory:) で存在チェックと「ディレクトリかどうか」を同時に取得できる
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue else { return [] }
        
        do {
            // ディレクトリ内の要素をURLの配列として取得して返す
            // includingPropertiesForKeys: nil だと追加の属性情報は取らず、URLだけ取得する
            return try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
        } catch let error {
            // 取得に失敗した場合のログ出力
            print("Unable to get directory contents: \(error.localizedDescription)")
        }
        
        // エラー時は空配列を返す
        return []
    }
}
