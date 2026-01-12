//
//  WebServiceHelper.m
//  softphone
//
//  Created by Anton Shavarin on 22/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "WebServiceHelper.h"

@implementation WebServiceHelper

+ (instancetype)sharedHelper {
    static WebServiceHelper *sharedHelper = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedHelper = [[WebServiceHelper alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedHelper;
}

- (NSString*) generateAuthSessionRequestFromContact: (Contact*) contact {
    
    NSString *callManagerString = [[[NSString stringWithFormat:@"%@:CallManager:%@", contact.username, contact.password] MD5String] lowercaseString];
    NSString *registerString = [[[NSString stringWithFormat:@"REGISTER:%@", contact.uri] MD5String] lowercaseString];
    NSString *sendResponseString = [[[NSString stringWithFormat:@"%@:%@:%@:%@:%@:%@",
                                callManagerString, contact.nonce, contact.nc, contact.cnonce, contact.qop, registerString] MD5String] lowercaseString];
    NSString * sipAuthSessionRequestString = [NSString stringWithFormat:
                                        @"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
                                        @"<SIPAuthSessionRequest>\n"
                                        @"<username>%@</username>\n"
                                        @"<realm>%@</realm>\n"
                                        @"<algorithm>%@</algorithm>\n"
                                        @"<uri>%@</uri>\n"
                                        @"<nonce>%@</nonce>\n"
                                        @"<cnonce>%@</cnonce>\n"
                                        @"<nc>%@</nc>\n"
                                        @"<qop>%@</qop>\n"
                                        @"<response>%@</response>\n"
                                        @"<opaque>%@</opaque>\n"
                                        @"</SIPAuthSessionRequest>\n",
                                        contact.username,
                                        contact.realm,
                                        contact.algorithm,
                                        contact.uri,
                                        contact.nonce,
                                        contact.cnonce,
                                        contact.nc,
                                        contact.qop,
                                        sendResponseString,
                                        contact.opaque ];
    
    return sipAuthSessionRequestString;
}

- (NSString*) getUrlDomainFromString: (NSString*) urlString {
    NSURL* url = [NSURL URLWithString:urlString];
    NSString* domain = [url host];
    return domain;
}

@end
