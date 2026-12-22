#import <Foundation/Foundation.h>

#import "Track.h"

NS_ASSUME_NONNULL_BEGIN

@interface AppleMusic : NSObject

@property(nonatomic, strong, nullable) Track *current_track;
@property(nonatomic, strong) NSCache<NSString *, NSString *> *cache;

- (nullable Track *)getCurrentSong;
- (nullable NSString *)getAlbumCoverUrl:(NSString *)title artist:(NSString *)artist;

@end

NS_ASSUME_NONNULL_END
