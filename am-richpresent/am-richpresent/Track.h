#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface Track : NSObject

@property(nonatomic, copy) NSString *title;
@property(nonatomic, copy) NSString *artist;
@property(nonatomic, copy, nullable) NSString *coverURL;
@property(nonatomic, copy, nullable) NSString *album;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTitle:(NSString *)title artist:(NSString *)artist coverURL:(nullable NSString *)coverURL album:(nullable NSString *)album;

@end

NS_ASSUME_NONNULL_END
