import Foundation
import CoreData

@objc(VideoRecord)
public class VideoRecord: NSManagedObject {
    @NSManaged public var id: UUID?
    @NSManaged public var fileName: String?
    @NSManaged public var fileURL: String? // 音频文件URL
    @NSManaged public var videoURL: String? // 原始视频文件URL
    @NSManaged public var fileSize: Double
    @NSManaged public var duration: Double
    @NSManaged public var resolution: String?
    @NSManaged public var importDate: Date?
}

extension VideoRecord {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<VideoRecord> {
        return NSFetchRequest<VideoRecord>(entityName: "VideoRecord")
    }
}
