//
//  Created by Stas Okunskiy on 25.04.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

#import "AppDelegate.h"

@interface Parsed : NSObject

@property (nonatomic, strong, readonly) Vcard *vcard;
@property (nonatomic, strong, readonly) NSUUID *uuid;
@property (nonatomic, strong, readonly) NSString *displayName;
@property (nonatomic, strong, readonly) NSString *displayAddress;
@property (nonatomic, strong, readonly) NSString *textDateDuration;
@property (nonatomic, strong, readonly) NSNumber *duration;
@property (nonatomic, strong, readonly) NSString *schema;
@property (nonatomic, strong, readonly) NSString *type;
@property (nonatomic, strong, readonly) NSString *uri;
@property (nonatomic, strong, readonly) NSString *sipUri;
@property (nonatomic, strong, readonly) NSString *phoneNumber;
@property (nonatomic, strong, readonly) NSString *extNumber;
@property (nonatomic, strong, readonly) NSDate   *date;
@property (nonatomic, strong, readonly) NSDate   *time;
@property (nonatomic, strong, readonly) NSNumber *isAON;
@property (nonatomic, strong, readonly) NSNumber *isVideo;
@property (nonatomic, strong, readonly) UIImage  *image;
@property (nonatomic, strong, readonly) NSNumber *isDialer;
@property (nonatomic, strong, readonly) NSString *callKitUri;
@property (nonatomic) BOOL hashStreamVideo;
@property (nonatomic) BOOL incoming;

+ (Parsed *) shared;

- (NSString *) parsedSchemaToCall:(NSString *)uri ;
- (void) setIsDialerVC:(BOOL)isDealer;
- (NSString *) parsedUriFoType:(NSString *)uri;
- (BOOL) parsedHistory:(NSManagedObject *)object;
- (BOOL) parsedCallHistory:(NSDictionary *)callDic;
- (BOOL) parsedCallDictionary:(NSDictionary *)callDic;

- (NSString *) parsedSchema:(NSString *)phone ;
- (void) formateDeteAndDuration:(NSDate *)time duration:(NSNumber *)duration;
- (NSString *) uriFoType:(NSString *)uri;

@end


typedef struct uri_data_t{
    enum
    {
        URI_SCHEME_TEL,
        URI_SCHEME_SIP,
        URI_SCHEME_H323,
    }
    sip_scheme;
    
    const char *uri;
    const char *schema;
    const char *displayName;
    const char *username;
    const char *phoneNumber;
    const char *withoutDisplayName; // "iPhone 6 Svetets"
    const char *hostname;
    const char *number;
    const char *AOR; //AOR "example" <sip:username@hostname.com> -> username@hostname.com
    const char *normalized; // "example" <sip:username@hostname.com> -> sip:i6@tele.svetets.ru
} uri_data_t;

@interface ParsedUri : NSObject

@property (nonatomic, strong, readonly) NSString * scheme;
@property (nonatomic, strong, readonly) NSString * displayName;
@property (nonatomic, strong, readonly) NSString * username;
@property (nonatomic, strong, readonly) NSString * hostname;
@property (nonatomic, strong, readonly) NSString * number;
@property (nonatomic, strong, readonly) NSString * normalized;

- (NSString *) AOR; //AOR
- (NSString *) withoutDisplayName;
- (NSString *) contactNameForDomain: (NSString *) domain;
- (NSString *) correctedURIForDomain: (NSString *) domain;
@end

@interface NSString (URIParser)

- (ParsedUri *) parseUri;
- (NSString *)  phone; //returns in human readable form +7 (555) 555-55-55
- (NSString *)  humanReadableURI;
- (NSString *)  strippedDigits;
- (NSString *)  phoneNumber; //returns if the scheme is tel or username is 10 digits


@end

