#import <Foundation/Foundation.h>
#import <sys/socket.h>
#import <sys/un.h>
#import <unistd.h>

int main(int argc, const char *argv[]) {
  @autoreleasepool {

    NSError *error = nil;
    NSDictionary *configDictionary =
        [NSDictionary dictionaryWithContentsOfFile:@"./config.plist"];
    NSString *clientId = configDictionary[@"CLIENT_ID"];

    if (!configDictionary) {
      [@{@"CLIENT_ID" : @"YOUR_CLIENT_ID"} writeToFile:@"./config.plist"
                                            atomically:YES];
      printf("Edit you CLIENT_ID in config.plist and relaunch the program\n");
      return EXIT_FAILURE;
    }

    if (!clientId || [clientId isEqualToString:@"YOUR_CLIENT_ID"]) {
      printf("Missing environnement key, please fill the CLIENT_ID\n");
      return EXIT_FAILURE;
    }

    int finalFd = -1;

    NSUInteger i = 0;
    while (i < 10) {
      NSString *socketPath = [NSString
          stringWithFormat:@"%@/discord-ipc-%lu", NSTemporaryDirectory(), i];
      int fd = socket(PF_LOCAL, SOCK_STREAM, 0);
      struct sockaddr_un address = {0};
      if (fd == -1) {
        i++;
        continue;
      }
      address.sun_family = AF_UNIX;
      strlcpy(address.sun_path, socketPath.UTF8String,
              sizeof(address.sun_path));
      if (connect(fd, (struct sockaddr *)&address, sizeof(address)) == 0) {
        finalFd = fd;
        break;
      }
      close(fd);
      i++;
    }

    if (finalFd == -1) {
      printf("Discord is not connected, open Discord and retry.\n");
      return EXIT_FAILURE;
    }

    NSData *data = [NSJSONSerialization dataWithJSONObject:@{
      @"v" : @1,
      @"client_id" : clientId
    }
                                                   options:0
                                                     error:&error];

    if (!data) {
      printf("%s\n", [error description].UTF8String);
      return EXIT_FAILURE;
    }

    uint32_t header[2] = {0, (uint32_t)data.length};
    ssize_t sent = write(finalFd, header, sizeof(header));
    if (sent != sizeof(header)) {
      printf("Impossible d'envoyer l'en-tête\n");
      return EXIT_FAILURE;
    }
  }
  return EXIT_SUCCESS;
}
