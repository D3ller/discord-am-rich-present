#import "AppleStatusBar.h"
#import <AppKit/AppKit.h>

@implementation AppleStatusBar

- (instancetype)init {
    self = [super init];
    if (self) {
        _statusItem = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
        NSImage *image = [NSImage imageWithSystemSymbolName:@"music.note.list"
                                   accessibilityDescription:@"Apple Music, Discord Rich Present"];
        image.template = YES;
        _statusItem.button.image = image;

        NSMenu *menu = [[NSMenu alloc] init];
        [menu addItemWithTitle:@"Quit AM Rich Present"
                        action:@selector(terminate:)
                 keyEquivalent:@"q"];

        _statusItem.menu = menu;
    }
    return self;
}

@end
