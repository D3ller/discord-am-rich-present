#import "Track.h"

@implementation Track

- (instancetype)initWithTitle:(NSString *)title artist:(NSString *)artist coverURL:(nullable NSString *)coverURL album:(nullable NSString *)album duration:(double)duration position:(double)position isPlaying:(BOOL)isPlaying {
  self = [super init];
  if (self) {
    _title = title;
    _artist = artist;
    _coverURL = coverURL;
    _album = album;
    _duration = duration;
    _position = position;
    _isPlaying = isPlaying;
  }
  return self;
}

- (NSString *)description {
  return [NSString stringWithFormat:@"Title: %@ "
                                    @"Artist: %@ "
                                    @"CoverURL: %@ ",
                                    _title, _artist,
                                    _coverURL
  ];
}

@end
