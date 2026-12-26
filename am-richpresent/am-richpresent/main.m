#import <Foundation/Foundation.h>

#import <sys/socket.h>
#import <sys/un.h>
#import <unistd.h>

#import "AppleStatusBar.h"
#import "AppleMusic.h"


static BOOL sendMessage(int fd, uint32_t type, NSDictionary *dic) {

    NSError *error = nil;

    NSData *data = [NSJSONSerialization dataWithJSONObject:dic options:0 error:&error];
    if (!data) {
        printf("[ERROR]: %s\n", [error description].UTF8String);
        return NO;
    }

    uint32_t header[2] = {type, (uint32_t)data.length};
    ssize_t sent = write(fd, header, sizeof(header));

    if (sent != sizeof(header)) {
        return NO;
    }

    sent = write(fd, data.bytes, data.length);
    if (sent != (ssize_t)data.length) {
        return NO;
    }

    return YES;
}

static NSDictionary *_Nullable readReply(int fd) {

    NSError *error = nil;

    uint32_t reply[2] = {0};
    ssize_t received = read(fd, reply, sizeof(reply));

    if (received != sizeof(reply)) {
        return nil;
    }

    int responseType = reply[0];
    int responseSize = reply[1];

    if (responseType == 2) {
        printf("[ERROR]: Discord closed connection\n");
        return nil;
    }

    NSMutableData *body = [NSMutableData dataWithLength:responseSize];

    received = read(fd, body.mutableBytes, body.length);
    if (received != (ssize_t)body.length) {
        return nil;
    }

    NSDictionary *response = [NSJSONSerialization JSONObjectWithData:body options:0 error:&error];
    if (response == nil) {
        printf("[ERROR]: %s\n", [error description].UTF8String);
        return nil;
    }

    return response;
}

static BOOL verifyClientId(NSString *clientId) {

    if ([clientId isEqualToString:@"YOUR_CLIENT_ID"]) {
        printf("[ERROR]: Invalid CLIENT_ID, run\n"
               "defaults write moe.molly.am-richpresent CLIENT_ID <your id>\n");
        return NO;
    }

    return YES;
}

static int connectDiscord(void) {
    NSUInteger i = 0;

    while (i < 10) {
        NSString *socketPath =
            [NSString stringWithFormat:@"%@/discord-ipc-%lu", NSTemporaryDirectory(), i];
        int fd = socket(PF_LOCAL, SOCK_STREAM, 0);
        struct sockaddr_un address = {0};
        if (fd == -1) {
            i++;
            continue;
        }
        address.sun_family = AF_UNIX;
        strlcpy(address.sun_path, socketPath.UTF8String, sizeof(address.sun_path));
        if (connect(fd, (struct sockaddr *)&address, sizeof(address)) == 0) {
            return fd;
        }
        close(fd);
        i++;
    }

    return -1;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {

        setvbuf(stdout, NULL, _IOLBF, 0);

        NSUserDefaults *userDefault =
            [[NSUserDefaults alloc] initWithSuiteName:@"moe.molly.am-richpresent"];
        NSString *clientId = [userDefault stringForKey:@"CLIENT_ID"];

        [userDefault registerDefaults:@{@"buttonEnabled" : @YES}];
        BOOL buttonEnabled = [userDefault boolForKey:@"buttonEnabled"];

        if (clientId == nil) {
            // my bot client id (named "Apple Music")
            clientId = @"1584306268460552475";
        }

        if (!verifyClientId(clientId)) {
            return EXIT_FAILURE;
        }

        int finalFd = connectDiscord();

        while (finalFd == -1) {
            sleep(20);
            finalFd = connectDiscord();
        }

        NSDictionary *payload = @{@"v" : @1, @"client_id" : clientId};
        if (!sendMessage(finalFd, 0, payload)) {
            return EXIT_FAILURE;
        }

        NSDictionary *response = readReply(finalFd);
        if (response == nil) {
            return EXIT_FAILURE;
        }

        if (![response[@"evt"] isEqualToString:@"READY"]) {
            printf("[ERROR]: Discord is not ready\n");
            return EXIT_FAILURE;
        }

        printf("Apple Music RPC is Ready\n");

        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        
        NS_VALID_UNTIL_END_OF_SCOPE AppleStatusBar *statusBar = [AppleStatusBar new];
        AppleMusic *appleMusic = [[AppleMusic alloc] init];

        NSTimer *timer = [NSTimer
            scheduledTimerWithTimeInterval:15.0
                                   repeats:YES
                                     block:^(NSTimer *_Nonnull timer) {
                                       Track *currentSong = [appleMusic getCurrentSong];

                                       NSMutableDictionary *args = [NSMutableDictionary dictionary];
                                       args[@"pid"] = @(getpid());

                                       if (currentSong != nil) {
                                           NSMutableDictionary *activity =
                                               [NSMutableDictionary dictionary];
                                           activity[@"type"] = @2;
                                           activity[@"details"] =
                                               currentSong.isPlaying == 1
                                                   ? currentSong.title
                                                   : [NSString stringWithFormat:@"⏸ %@",
                                                                                currentSong.title];
                                           activity[@"state"] = currentSong.artist;

                                           if (buttonEnabled) {
                                               activity[@"buttons"] = @[ @{
                                                   @"label" : @"GitHub Repository",
                                                   @"url" : @"https://github.com/D3ller/"
                                                            @"discord-am-rich-present"
                                               } ];
                                           }

                                           if ([currentSong isPlaying]) {
                                               time_t now = time(NULL);
                                               long long start =
                                                   ((long long)now -
                                                    (long long)[currentSong position]) *
                                                   1000;
                                               long long end =
                                                   start + (long long)[currentSong duration] * 1000;

                                               activity[@"timestamps"] =
                                                   @{@"start" : @(start),
                                                     @"end" : @(end)};
                                           }

                                           if (currentSong.coverURL != nil) {
                                               activity[@"assets"] = @{
                                                   @"large_image" : [currentSong coverURL],
                                                   @"large_text" : [currentSong album]
                                                       ?: currentSong.title
                                               };
                                           }

                                           args[@"activity"] = activity;
                                       }

                                       NSDictionary *newPayload = @{
                                           @"cmd" : @"SET_ACTIVITY",
                                           @"nonce" : NSUUID.UUID.UUIDString,
                                           @"args" : args
                                       };

                                       if (!sendMessage(finalFd, 1, newPayload)) {
                                           exit(EXIT_FAILURE);
                                       }

                                       NSDictionary *newResponse = readReply(finalFd);
                                       if (!newResponse) {
                                           exit(EXIT_FAILURE);
                                       }

                                       if ([newResponse[@"evt"] isEqual:@"ERROR"]) {
                                           printf("[ERROR]: %s\n",
                                                  [newResponse[@"data"][@"message"] UTF8String]);
                                           exit(EXIT_FAILURE);
                                       }
                                     }];

        [timer fire];
        [NSApp run];
    }

    return EXIT_SUCCESS;
}
