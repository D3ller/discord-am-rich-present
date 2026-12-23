#import "Track.h"

@implementation Track

- (instancetype)initWithTitle:(NSString *)title artist:(NSString *)artist coverURL:(nullable NSString *)coverURL album:(nullable NSString *)album {
  self = [super init];
  if (self) {
    _title = title;
    _artist = artist;
    _coverURL = coverURL;
    _album = album;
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
