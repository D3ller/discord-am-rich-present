#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface Track : NSObject

@property(nonatomic, copy) NSString *title;
@property(nonatomic, copy) NSString *artist;
@property(nonatomic, copy, nullable) NSString *album;

// 1 = play else pause
@property(nonatomic, assign) BOOL isPlaying;

@property(nonatomic, assign) double duration;
@property(nonatomic, assign) double position;

@property(nonatomic, copy, nullable) NSString *coverURL;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTitle:(NSString *)title artist:(NSString *)artist coverURL:(nullable NSString *)coverURL album:(nullable NSString *)album duration:(double)duration position:(double)position isPlaying:(BOOL)isPlaying;

@end

NS_ASSUME_NONNULL_END
