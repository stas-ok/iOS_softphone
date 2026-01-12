//
//  QueryServerContact.m
//  phone-voip
//
//  Created by Stas Okunskiy on 27.09.17.
//  Copyright © 2017 Svetets. All rights reserved.
//


#import "WebServiceManager.h"
//#import "AFNetworking.h"

@interface WebServiceManager(){
    // GCD-related fields
    dispatch_queue_t queue;
    dispatch_group_t group;
}

@end

@implementation WebServiceManager

- (instancetype)init {
    self = [super init];
    if (self) {
        group = dispatch_group_create();
        queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0);
        dispatch_set_context( group, (__bridge void *)(self));
        //isRunning = NO;
    }
    return self;
}

/******************************/

- (BOOL) getListOfContacts:(NSDictionary *)dic {
    
    // @weakify(self);
    if (self.isRunning) {
        return YES;
    }
    
    NSString *URL = dic[@"Contacts-Url"];
    
    if (URL != nil) {
        if(URL.length){
            
            self.isRunning = YES;
            
            dispatch_group_async( group, queue,^{
                //@strongify(self);
                // init DBManager here, otherwise the exception notification will not be hit
                [DBManager sharedManager];
                Contact* contact = [[ContactAdapter sharedAdapter] createContactFromDictionary:dic];
                
                if (contact.password != nil) {
                    if ([contact.password length]) {
                        
                        NSString * sipAuthSessionRequest = [[WebServiceHelper sharedHelper] generateAuthSessionRequestFromContact:contact];
                        
                        NSData * sipAuthRequestData = [sipAuthSessionRequest dataUsingEncoding: NSUTF8StringEncoding];
                        
                        self.url = [NSURL URLWithString:[URL stringByTrimmingCharactersInSet: [NSCharacterSet characterSetWithCharactersInString:@"<>"]]];
                        
                        self.isRunning = [self sendAuthRequestData:sipAuthRequestData withURL:self.url backBlock:^(NSData *data) {
                            // @strongify(self);
                            self.xml = [[XmlParser alloc] initWithXMLData:data];
                            NSDictionary *dictionary = [[NSDictionary alloc] initWithDictionary: self.xml.dictionary];
                            NSDictionary *AuthSessionResponseDictionary = dictionary[@"SIPAuthSessionResponse"];
                            NSDictionary *AuthSessionIDDictionary = AuthSessionResponseDictionary[@"AuthSessionID"];
                            authSessionID =  AuthSessionIDDictionary[@"value"];
                            DDLogDebug(@"AuthSessionID: %@ \n\n", authSessionID);
                            
                            self.isRunning = [self sendGetContactsRequest:self.url callback:^(NSData *data) {
                                if (data != nil) {
                                    NSString *sipContactResponse = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                                    
                                    NSData* cdata = [sipContactResponse dataUsingEncoding:NSUTF8StringEncoding];
                                    
                                    ///////////////////////////////////////
                                    /// XMLParser new logic goes here:
                                    ///////////////////////////////////////
                                    XmlParser* parser = [[XmlParser alloc] init];
                                    // vcards is a collection of VCard model objects
                                    NSMutableArray<VcardModel*>* vcards = [parser parseXMLWithData:cdata];
                                    
                                    if (vcards != nil) {
                                        if (vcards.count != 0) {
                                            dispatch_async(dispatch_get_main_queue(), ^{
                                                [[DBManager sharedManager] insertContactsIntoDB:vcards];
                                                [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                                            });
                                            
                                        }
                                        else {
                                            DDLogDebug(@"vcards collection is empty after parsing");
                                              dispatch_async(dispatch_get_main_queue(), ^{
                                                  [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                                              });
                                        }
                                    }
                                    else {
                                        DDLogDebug(@"vcards collection is nil after parsing");
                                        dispatch_async(dispatch_get_main_queue(), ^{
                                            [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                                        });                                    }
                                }
                                else {
                                    DDLogDebug(@"sendGetContactsRequest Response data is nil");
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                                    });                                }
                            }];
                        }];
                    }
                    else {
                        DDLogDebug(@"Password collection length is incorrect");
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                        });
                        
                    }
                }
                else {
                    DDLogDebug(@"Password is nil");
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                    });
                    
                }
            });
        }
    }
    else {
        DDLogDebug(@"Unable to get url from dictionary in class method getListOfContacts");
    }
    return self.isRunning;
}

static NSString * authSessionID = nil;
- (BOOL) sendAuthRequestData:(NSData *)requestData withURL:(NSURL *)url backBlock:(void (^)(NSData*data))callbackData{
    //NSError * error = nil;
    //NSHTTPURLResponse * response = nil;
    NSMutableURLRequest * request = [[NSMutableURLRequest alloc] initWithURL:url];
    [request setHTTPMethod: @"POST"];
    [request setHTTPBody:requestData];
    [request setValue: @"application/xml; charset=UTF-8" forHTTPHeaderField: @"Content-type"];
    
    // DDLogDebug(@"Sending contacts server authorization request");
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        
        if (response != nil) {
            if(httpResponse.statusCode == 200){
                callbackData(data);
            }else{
                if (error)   // DDLogDebug(@"Error -> %@ \n", error.localizedDescription);
                    // // DDLogDebug(@"\n\n Contact query failed with error: %@", [NSHTTPURLResponse localizedStringForStatusCode: httpResponse.statusCode]);
                    dispatch_group_async(self->group, dispatch_get_main_queue(), ^{
                        [[NSNotificationCenter defaultCenter] postNotificationName: kContactsQueryDidCompleteNotificationWithError object:nil];
                    });
            }
        }
        else {
            dispatch_group_async(self->group, dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName: kContactsQueryDidCompleteNotificationWithError object:nil];
            });
        }
    }];
    [dataTask resume];
    
    return YES;
}

- (BOOL) sendGetContactsRequest:(NSURL *)url callback:(void (^)(NSData*data))callbackData{
    if( authSessionID){
        NSString * contactRequest = [NSString stringWithFormat:
                                     @"<ContactsRequest>\r\n"
                                     @"<AuthSessionID>%@</AuthSessionID>\r\n"
                                     @"</ContactsRequest>\r\n",
                                     authSessionID
                                     ];
        NSData * sipContactRequestData = [contactRequest dataUsingEncoding: NSUTF8StringEncoding];
        
        NSMutableURLRequest * request = [[NSMutableURLRequest alloc] initWithURL: url];
        [request setHTTPMethod: @"POST"];
        [request setHTTPBody: sipContactRequestData];
        [request setValue: @"application/xml; charset=UTF-8" forHTTPHeaderField: @"Content-type"];
        
        // DDLogDebug(@"Sending contacts query request");
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
            if(httpResponse.statusCode == 200){
              //  // DDLogDebug(@"\n\n Send Reply Data: %@", [NSHTTPURLResponse localizedStringForStatusCode: httpResponse.statusCode]);
                callbackData(data);
            }else{
                if (error) // DDLogDebug(@"Error -> %@ \n", error.localizedDescription);
                {
                    DDLogDebug(@"\n\n Contact query failed with error: %@", [NSHTTPURLResponse localizedStringForStatusCode: httpResponse.statusCode]);
                }
                callbackData(nil);
            }
        }];
        [dataTask resume];
        
        return YES;
    }else{
        return NO;
    }
}

- (void) sendRegisterTokenRequest: (NSString*) token callback: (void (^)(BOOL isDone))callback {
  
    NSString* requestString;
#if isSendTest // DEBUG
    requestString = [NSString stringWithFormat: @"https://test84.cloudpbx.rt.ru/mobile_gate/registerUserDevice"];
#else
    if (![[SettingsManager sharedSettingsManager] useTestPushEnvironment]) {
        if ([SettingsManager sharedSettingsManager].pushNotificationUrl == nil || [[SettingsManager sharedSettingsManager].pushNotificationUrl isEqualToString:@""]) {
            requestString = [NSString stringWithFormat: @"https://test84.cloudpbx.rt.ru/mobile_gate/registerUserDevice"];
        }
        else {
            requestString = [NSString stringWithFormat: @"https://%@/mobile_gate/registerUserDevice", [SettingsManager sharedSettingsManager].pushNotificationUrl];
        }
    }
    else {
        // if used test environment
        // Label is editable, use with caution
        requestString = [SettingsManager sharedSettingsManager].pushNotificationUrl;
    }
#endif

    NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:requestString]];

    // post parameters go here:
    request.HTTPMethod = @"POST";
    
    NSString *uniqueIdentifier = [[SettingsManager sharedSettingsManager] loadDeviceID];
    
    if (uniqueIdentifier != nil || ![uniqueIdentifier isEqualToString:@""]) {
        uniqueIdentifier = [[[UIDevice currentDevice] identifierForVendor] UUIDString];
    }
    
    NSString *deviceModel = @"IPhone"; //[[UIDevice currentDevice] platformString]; // will be generated later
    NSString *sipUri = [NSString stringWithFormat:@"%@@%@",[[SettingsManager sharedSettingsManager] AccountSipLogin], [[SettingsManager sharedSettingsManager] AccountSipDomain]];
    
    // basic authentication
    // Move to helper later
    NSString* loginString = [SettingsManager.sharedSettingsManager AccountSipLogin];
    NSString* passwordString = [SettingsManager.sharedSettingsManager AccountSipPassword];
    NSString* domainString = [SettingsManager.sharedSettingsManager AccountSipDomain];
    NSString *authStr = [NSString stringWithFormat:@"%@@%@:%@", loginString, domainString, passwordString];
//    NSString* authStr = [NSString stringWithFormat:@"%@:%@", @"kukshev@SSv02.16.rt.ru", @"kjuby7"];
    NSData *authData = [authStr dataUsingEncoding:NSASCIIStringEncoding];
    NSString *authValue = [NSString stringWithFormat:@"Basic %@", [authData base64EncodedStringWithOptions:0]];
    [request setValue:authValue forHTTPHeaderField:@"Authorization"];
//    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
//    NSMutableDictionary *mapData = [[NSMutableDictionary alloc]init];
//    [mapData setValue:@"iOS" forKey:@"devType"];
//    [mapData setValue:uniqueIdentifier forKey:@"devId"];
//    [mapData setValue:deviceModel forKey:@"devModel"];
//    [mapData setValue:sipUri forKey:@"sip_uri"];
//    [mapData setValue:@"register" forKey:@"action"];
//    [mapData setValue:@"IPhone" forKey:@"devName"];
//    [mapData setValue:token forKey:@"devToken"];
//    [mapData setValue:@"true" forKey:@"isTest"];

// if debug mode
#if isSendTest // DEBUG
    NSString *postBodyString = [NSString stringWithFormat: @"devType=iOS&devId=%@&devModel=%@&sip_uri=%@&action=register&devName=IPhone&devToken=%@&isTest=true", uniqueIdentifier, deviceModel, sipUri, token];
#else
    NSString *postBodyString = [NSString stringWithFormat: @"devType=iOS&devId=%@&devModel=%@&sip_uri=%@&action=register&devName=IPhone&devToken=%@&isTest=true", uniqueIdentifier, deviceModel, sipUri, token];
#endif
    
    XLog(@"post send -> %@", postBodyString);
//    NSData *postData = [NSJSONSerialization dataWithJSONObject:mapData options:0 error:&error];
    NSData* postData = [postBodyString dataUsingEncoding:NSUTF8StringEncoding];
    [request setHTTPBody:postData];
    
    AFSecurityPolicy *securityPolicy = [[AFSecurityPolicy alloc] init];
    [securityPolicy setAllowInvalidCertificates:true];
    [securityPolicy setValidatesDomainName:false];
    
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
    AFURLSessionManager *manager = [[AFURLSessionManager alloc] initWithSessionConfiguration:configuration];
    manager.securityPolicy = securityPolicy;

    NSURLSessionDataTask *dataTask = [manager dataTaskWithRequest:request
                                                   uploadProgress:nil
                                                 downloadProgress:nil completionHandler:^(NSURLResponse * _Nonnull response, id  _Nullable responseObject, NSError * _Nullable error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;

                if (error) {
                    DDLogInfo(@"Error : %@ \n %@", NSStringFromSelector(_cmd), [error localizedDescription]);
                    DDLogDebug(@"httpResponse : %@",httpResponse);
                    
        //            NSDictionary *dict = [self JSONFromFile];
        //            XLog(@"\n\n error : File json -> %@", dict);
        //            NSDictionary *configDictionary = [dict objectForKey:@"config"];
        //            XLog(@"\n\n error : File json 1 -> %@", configDictionary);
        //            BOOL isVideo = [configDictionary objectForKey:@"isVideo"];
        //            NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
        //            [def setBool:isVideo forKey:kIsNeedVideo];
        //            if ([def synchronize]) {
        //                XLog(@"is need video -> %@", isNeedVideo ? @"YES":@"NO");
        //            }

                    callback(NO);
                    
                }else if(httpResponse.statusCode == 200){
                    NSDictionary *jsonData = (NSDictionary *)responseObject;
                    [SettingsManager.sharedSettingsManager saveDeviceID:uniqueIdentifier];
                    NSDictionary *configDictionary = [jsonData objectForKey:@"config"];
                    XLog(@"\n\n json -> %@", configDictionary);
                    BOOL isVideo = [configDictionary objectForKey:@"isVideo"];
                    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
                    [def setBool:isVideo forKey:kIsNeedVideo];
                    if ([def synchronize]) {
                        XLog(@"is need video -> %@", isNeedVideo ? @"YES":@"NO");
                    }
                    DDLogDebug(@"Successfully registered token: %@ jsonData : %@ at url: %@", token, jsonData, requestString);
                    callback(YES);
                }else{
                    
                    NSDictionary *dict = [self JSONFromFile];
                    XLog(@"\n\n File json -> %@", dict);
                    DDLogDebug(@"httpResponse : %@",httpResponse);
                    callback(NO);
                }
    }];
#if 0
    NSURLSessionDataTask *dataTask = [manager dataTaskWithRequest:request completionHandler:^(NSURLResponse * response, id responseObject, NSError * error) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;

        if (error) {
            DDLogInfo(@"Error : %@ \n %@", NSStringFromSelector(_cmd), [error localizedDescription]);
            DDLogDebug(@"httpResponse : %@",httpResponse);
            
//            NSDictionary *dict = [self JSONFromFile];
//            XLog(@"\n\n error : File json -> %@", dict);
//            NSDictionary *configDictionary = [dict objectForKey:@"config"];
//            XLog(@"\n\n error : File json 1 -> %@", configDictionary);
//            BOOL isVideo = [configDictionary objectForKey:@"isVideo"];
//            NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
//            [def setBool:isVideo forKey:kIsNeedVideo];
//            if ([def synchronize]) {
//                XLog(@"is need video -> %@", isNeedVideo ? @"YES":@"NO");
//            }

            callback(NO);
            
        }else if(httpResponse.statusCode == 200){
            NSDictionary *jsonData = (NSDictionary *)responseObject;
            [SettingsManager.sharedSettingsManager saveDeviceID:uniqueIdentifier];
            NSDictionary *configDictionary = [jsonData objectForKey:@"config"];
            XLog(@"\n\n json -> %@", configDictionary);
            BOOL isVideo = [configDictionary objectForKey:@"isVideo"];
            NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
            [def setBool:isVideo forKey:kIsNeedVideo];
            if ([def synchronize]) {
                XLog(@"is need video -> %@", isNeedVideo ? @"YES":@"NO");
            }
            DDLogDebug(@"Successfully registered token: %@ jsonData : %@ at url: %@", token, jsonData, requestString);
            callback(YES);
        }else{
            
            NSDictionary *dict = [self JSONFromFile];
            XLog(@"\n\n File json -> %@", dict);
            DDLogDebug(@"httpResponse : %@",httpResponse);
            callback(NO);
        }
    }];
    
#endif
    
    [dataTask resume];
}

- (NSDictionary *)JSONFromFile {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"RegServer" ofType:@"json"];
    NSData *data = [NSData dataWithContentsOfFile:path];
    return [NSJSONSerialization JSONObjectWithData:data options:kNilOptions error:nil];
}

@end
