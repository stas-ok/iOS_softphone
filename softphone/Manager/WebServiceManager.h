//
//  QueryServerContact.h
//
//  Created by Anton Shavarin on 22.08.18.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import "AppDelegate.h"
#import <Foundation/Foundation.h>
#import "Constants.h"
#import "DBManager.h"
#import "XmlParser.h"
#import "PropertiesHelper.h"
#import "Contact.h"
#import "WebServiceHelper.h"
#import "ContactAdapter.h"
#import "AFNetworking.h"

@interface WebServiceManager: NSObject <NSURLConnectionDelegate, NSURLSessionDelegate>


@property(nonatomic)BOOL isRunning;
@property(nonatomic, strong) NSURL * url;
@property (nonatomic, strong) XmlParser *xml;

- (BOOL) getListOfContacts:(NSDictionary *)dic;
- (BOOL) sendAuthRequestData:(NSData *)requestData withURL:(NSURL *)url backBlock:(void (^)(NSData*data))callbackData;

// Move this method to communication manager after merging with 'refactoring' branch
- (void) sendRegisterTokenRequest: (NSString*) token callback: (void (^)(BOOL isDone))callback;

@end
