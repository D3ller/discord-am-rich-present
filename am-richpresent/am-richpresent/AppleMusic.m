#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>

#import "AppleMusic.h"

@implementation AppleMusic

- (instancetype)init {

    self = [super init];

    if (self) {
        _cache = [[NSCache alloc] init];
        _cache.name = @"coverURLCache";
        _cache.countLimit = 200;
    }

    return self;
}

- (nullable Track *)getCurrentSong {

    NSArray *appleMusicApp =
        [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.Music"];
    Track *finalTrack = nil;

    if ([appleMusicApp count] > 0) {

        NSDictionary *error = nil;
        NSString *coverURL = nil;

        NSString *appleScript = @"tell application \"Music\" to if player state is "
                                @"in {paused,playing} then "
                                @"(artist of current track) & (ASCII character 31) "
                                @"& (name of current track) & (ASCII character 31) "
                                @"& (album of current track) & (ASCII character 31)"
                                @"& (duration of current track) & (ASCII character 31) "
                                @"& player position & (ASCII character 31) "
                                @"& player state";

        NSLog(@"%@", appleScript);
        
        NSAppleScript *script = [[NSAppleScript alloc] initWithSource:appleScript];
        NSString *scriptResult = [script executeAndReturnError:&error].stringValue;

        if (error.count > 0) {
            NSLog(@"%@", error);
            return nil;
        }

        NSArray *appleMusicTrack = [scriptResult componentsSeparatedByString:@"\x1F"];

        if (appleMusicTrack.count < 6) {
            return nil;
        }

        NSString *title = appleMusicTrack[1];
        NSString *artist = appleMusicTrack[0];
        NSString *album = appleMusicTrack[2];
        double duration = [appleMusicTrack[3] doubleValue];
        double position = [appleMusicTrack[4] doubleValue];
        BOOL isPlaying = [[NSString stringWithFormat:@"%@", appleMusicTrack[5]] isEqualToString:@"playing"];
        
        NSString *cacheKey = [NSString stringWithFormat:@"%@\x1F%@", artist, title];
        NSString *cacheCoverUrl = [_cache objectForKey:cacheKey];

        if (cacheCoverUrl == nil) {
            coverURL = [self getAlbumCoverUrl:title artist:artist];
            if (coverURL != nil) {
                [_cache setObject:coverURL forKey:cacheKey];
            }
        } else {
            coverURL = cacheCoverUrl;
        }

        finalTrack = [[Track alloc] initWithTitle:appleMusicTrack[1]
                                           artist:appleMusicTrack[0]
                                         coverURL:coverURL
                                            album:album
                                         duration:duration position:position isPlaying:isPlaying];

        _current_track = finalTrack;
    }
    return finalTrack;
}

- (nullable NSString *)getAlbumCoverUrl:(NSString *)title artist:(NSString *)artist {

    __block NSString *coverURL = nil;
    dispatch_semaphore_t done = dispatch_semaphore_create(0);

    NSURLComponents *url = [NSURLComponents componentsWithString:@"https://api.deezer.com/search"];

    url.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"q"
                                    value:[NSString stringWithFormat:@"%@ %@", artist, title]],
        [NSURLQueryItem queryItemWithName:@"limit" value:@"10"],
    ];

    [[NSURLSession.sharedSession
          dataTaskWithURL:url.URL
        completionHandler:^(NSData *_Nullable data, NSURLResponse *_Nullable response,
                            NSError *_Nullable error) {
          if (error == nil && data != nil) {
              NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data
                                                                   options:0
                                                                     error:nil];
              for (NSDictionary *track in json[@"data"]) {
                  if ([track[@"artist"][@"name"] caseInsensitiveCompare:artist] == NSOrderedSame &&
                      [track[@"title"] caseInsensitiveCompare:title] == NSOrderedSame) {
                      coverURL = track[@"album"][@"cover_big"];
                      break;
                  }
              }
          }

          dispatch_semaphore_signal(done);
        }] resume];

    dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));
    return coverURL;
}

@end
