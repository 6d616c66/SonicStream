import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    let persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "VideoToAudio")
        container.loadPersistentStores { storeDescription, error in
            if let error = error {
                print("❌ Core Data store failed to load: \(error)")
                fatalError("Core Data store failed: \(error)")
            }
            print("✅ Core Data store loaded: \(storeDescription)")
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    private lazy var backgroundContext: NSManagedObjectContext = {
        let context = persistentContainer.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }()
    
    func saveRecord(fileName: String, fileURL: String, videoURL: String? = nil, size: Double, duration: Double, resolution: String) {
        let bgContext = backgroundContext
        bgContext.performAndWait {
            let record = VideoRecord(context: bgContext)
            record.id = UUID()
            record.fileName = fileName
            record.fileURL = fileURL
            record.videoURL = videoURL
            record.fileSize = size
            record.duration = duration
            record.resolution = resolution
            record.importDate = Date()
            
            do {
                try bgContext.save()
                print("✅ Record saved: \(fileName)")
            } catch {
                print("❌ Failed to save record: \(error)")
            }
        }
    }
    
    func fetchRecentRecords() -> [VideoRecord] {
        let request: NSFetchRequest<VideoRecord> = VideoRecord.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "importDate", ascending: false)]
        request.fetchLimit = 20 // 限制最近20条记录
        
        do {
            let records = try context.fetch(request)
            print("✅ Fetched \(records.count) records")
            return records
        } catch {
            print("❌ Failed to fetch records: \(error)")
            return []
        }
    }
    
    func deleteRecord(_ record: VideoRecord) {
        let objectID = record.objectID
        let bgContext = backgroundContext
        bgContext.performAndWait {
            do {
                let bgRecord = try bgContext.existingObject(with: objectID)
                bgContext.delete(bgRecord)
                try bgContext.save()
                print("✅ Record deleted")
            } catch {
                print("❌ Failed to delete record: \(error)")
            }
        }
    }

    func clearAllRecords() {
        let bgContext = backgroundContext
        bgContext.performAndWait {
            let request: NSFetchRequest<NSFetchRequestResult> = VideoRecord.fetchRequest()
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)

            do {
                try bgContext.execute(deleteRequest)
                try bgContext.save()
                
                // Clear the main view context's cache to sync with database
                DispatchQueue.main.async {
                    self.context.reset()
                }
                print("✅ All records cleared")
            } catch {
                print("❌ Failed to clear records: \(error)")
            }
        }
    }
}
