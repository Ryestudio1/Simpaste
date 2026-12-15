import AppKit
import Vision
import UniformTypeIdentifiers

enum Recognition {
    case recognized(String), empty, failed
    var text:String? {
        if case let .recognized(value) = self { return value }
        return nil
    }
}

extension Clip {
    var localImage:URL? {
        guard files.count == 1, let url = files.first, url.isFileURL,
              ["png","jpeg","jpg","tif","tiff","heic","heif","webp","bmp"].contains(url.pathExtension.lowercased()) else { return nil }
        return url
    }
    var supportsOCR:Bool { data != nil || localImage != nil }
}

enum ImageReader {
    static func read(_ clip:Clip) -> Recognition {
        let source: CGImageSource?
        if let data = clip.data {
            source = CGImageSourceCreateWithData(data as CFData,nil)
        } else if let url = clip.localImage {
            // Skip remote volumes, cloud placeholders and non-regular files.
            guard let info = try? url.resourceValues(forKeys:[.volumeIsLocalKey,.isRegularFileKey,.isSymbolicLinkKey,.fileSizeKey]),
                  info.volumeIsLocal == true, info.isRegularFile == true, info.isSymbolicLink != true,
                  let size = info.fileSize, size <= 40_000_000 else { return .failed }
            var meta = stat()
            guard lstat(url.path,&meta) == 0, meta.st_flags & UInt32(SF_DATALESS) == 0 else { return .failed }
            source = CGImageSourceCreateWithURL(url as CFURL,nil)
        } else { return .failed }
        guard let source, let image = CGImageSourceCreateThumbnailAtIndex(source,0,[
            kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true,
            kCGImageSourceThumbnailMaxPixelSize:4096
        ] as CFDictionary) else { return .failed }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        do {
            let languages = try request.supportedRecognitionLanguages()
            let preferred = ["zh-Hans","en-US","zh-Hant"].filter(languages.contains)
            if !preferred.isEmpty { request.recognitionLanguages = preferred }
            try VNImageRequestHandler(cgImage:image,options:[:]).perform([request])
            let text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                .joined(separator:"\n").trimmingCharacters(in:.whitespacesAndNewlines)
            return text.isEmpty ? .empty : .recognized(text)
        } catch { return .failed }
    }
}

extension History {
    func configureOCR(_ enabled:Bool) {
        ocrEnabled = enabled
        if !enabled {
            generation += 1
            recognized.removeAll()
            index = 0
        }
        scheduleOCR()
    }
    func scheduleOCR() {
        guard ocrEnabled else { return }
        let live = Set(items.map(\.id))
        if !recognized.keys.allSatisfy(live.contains) {
            recognized = recognized.filter { live.contains($0.key) }
        }
        guard !ocrBusy, let clip = items.first(where:{ $0.supportsOCR && recognized[$0.id] == nil }) else { return }
        ocrBusy = true
        let token = generation
        DispatchQueue.global(qos:.utility).async { [weak self] in
            let result = autoreleasepool { ImageReader.read(clip) }
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.ocrBusy = false
                if self.ocrEnabled, self.generation == token, self.items.contains(where:{ $0.id == clip.id }) {
                    let selection = self.query.isEmpty ? nil : self.current?.id
                    self.recognized[clip.id] = result
                    if let selection, let newIndex = self.results.firstIndex(where:{ $0.id == selection }) {
                        self.index = newIndex
                    }
                }
                self.scheduleOCR()
            }
        }
    }
    func textClip(_ clip:Clip) -> Clip? {
        guard let text = recognized[clip.id]?.text else { return nil }
        return Clip(text:text)
    }
}
