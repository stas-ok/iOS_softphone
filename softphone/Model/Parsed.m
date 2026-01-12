//
//  Parsed.m
//  svetophon
//
//  Created by Stas Okunskiy on 25.04.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import "Parsed.h"
#import "AppDelegate.h"
#import "Tools.h"
#import "NSDate+Utilities.h"


#define regular @"[a-z A-Z]"
#define LIMIT_NUM 7

static BOOL isDialerVC;

@interface Parsed()

@property (nonatomic, strong, readwrite) Vcard *vcard;
@property (nonatomic, strong, readwrite) NSUUID *uuid;
@property (nonatomic, strong, readwrite) NSString *displayName;
@property (nonatomic, strong, readwrite) NSString *displayAddress;
@property (nonatomic, strong, readwrite) NSString *textDateDuration;
@property (nonatomic, strong, readwrite) NSNumber *duration;
@property (nonatomic, strong, readwrite) NSString *schema;
@property (nonatomic, strong, readwrite) NSString *type;
@property (nonatomic, strong, readwrite) NSString *uri;
@property (nonatomic, strong, readwrite) NSString *sipUri;
@property (nonatomic, strong, readwrite) NSString *phoneNumber;
@property (nonatomic, strong, readwrite) NSString *extNumber;
@property (nonatomic, strong, readwrite) NSDate   *date;
@property (nonatomic, strong, readwrite) NSDate   *time;
@property (nonatomic, strong, readwrite) NSNumber *isAON;
@property (nonatomic, strong, readwrite) NSNumber *isVideo;
@property (nonatomic, strong, readwrite) UIImage  *image;
@property (nonatomic, strong, readwrite) NSString *callKitUri;
@property (nonatomic, strong, readwrite) NSNumber *isDialer;

- (void) setIsDialerVC:(BOOL)isDealer;
- (BOOL) parsedCallHistory:(NSDictionary *)callDic;
// - (BOOL) parsedCallDictionary:(NSDictionary *)callDic;
@end

@implementation Parsed


@synthesize isDialer = isDialer;
@synthesize displayName = _displayName;
@synthesize textDateDuration = _textDateDuration;
@synthesize duration = _duration;
@synthesize schema = _schema;
@synthesize time = _time;
@synthesize date = _date;
@synthesize type = _type;
@synthesize uri = _uri;
@synthesize sipUri = _sipUri;
@synthesize phoneNumber = _phoneNumber;
@synthesize extNumber = _extNumber;
@synthesize isAON = _isAON;
@synthesize isVideo = _isVideo;
@synthesize image = _image;
@synthesize callKitUri = _callKitUri;

+ (Parsed *) shared {
    static dispatch_once_t p = 0;
    __strong static id _sharedObject = nil;
    dispatch_once(&p, ^{
        _sharedObject = [[self alloc] init];
    });
    return _sharedObject;
}

- (void) setIsDialerVC:(BOOL)isDealer{
    isDialerVC = isDealer;
}

- (NSNumber *) isDialer {
    return @(isDialerVC) ;
}


- (NSString *) uriFoType:(NSString *)uri{
    
    
    NSArray *array = [uri componentsSeparatedByString:@"@"];
    NSString *phone = [array firstObject];
    NSString *domain = DBManager.sharedManager.accountSIP.hostname;
    DDLogDebug(@"Parsed | UriFoType | array.count %lu | phone %@",(unsigned long)array.count, phone);
    
    if ([phone hasPrefix:@"sip:"]) {
        if (array.count == 1) {
            phone = [NSString stringWithFormat:@"%@@%@",phone,domain];
        }else if (array.count == 2){
            phone = uri;
        }
    }else if ([phone hasPrefix:@"tel:"]) {
        phone = [phone  stringByReplacingOccurrencesOfString:@"tel:" withString:@""];
        if (array.count == 1) {
            if ([phone hasPrefix:@"7"] && phone.length == 11)
                 phone = [NSString stringWithFormat:@"+%@",phone];
            phone = [NSString stringWithFormat:@"sip:%@@%@",phone,domain];
        }
    }else{
        phone = [NSString stringWithFormat:@"sip:%@@%@",phone,domain];
    }
    return phone;
}

- (NSString *) parsedUriFoType:(NSString *)uri{
    
    NSArray *array = [uri componentsSeparatedByString:@"@"];
    NSString *phone = [array firstObject];
    if ([phone hasPrefix:@"sip:"]) {
        phone = [phone  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
        return  kSchemeSip;
    }else if ([phone hasPrefix:@"tel:"]) {
        phone = [phone  stringByReplacingOccurrencesOfString:@"tel:" withString:@""];
        return kSchemeTel;
    }
    
    return [self parsedSchema:phone];
}

- (NSString *) parsedSchema:(NSString *)phone {
    NSError *error = nil;
    if (!phone.length || phone == nil) {
        DDLogInfo(@"\n\r no phone.length  %@ \n\r", phone);
        return phone;
    }
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regular
                                                                           options:NSRegularExpressionAllowCommentsAndWhitespace
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:phone
                                                       options:0
                                                         range:NSMakeRange(0, [phone length])
                                                  withTemplate:@""];
    
    DDLogInfo(@"\n\r is parsed Regular result  %@ \n\r", result);
    
    if (phone.length == result.length) {
        if (phone.length > LIMIT_NUM){
            return kSchemeTel;
        }else{
            return kSchemaExt;
        }
    }else{
        return  kSchemeSip;
    }
}

- (NSString *) parsedSchemaToCall:(NSString *)uri {
    
    NSArray *array = [uri componentsSeparatedByString:@"@"];
    NSString *phone = [array firstObject];
//    phone = [Tools.shared scannerTel:phone];
    
    if ([phone hasPrefix:@"sip:"]) {
        phone = [phone  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
    }else if ([phone hasPrefix:@"tel:"]) {
        phone = [phone  stringByReplacingOccurrencesOfString:@"tel:" withString:@""];
    }
    
    _uri = phone;

    NSError *error = nil;
    if (!phone.length || phone == nil) {
        DDLogInfo(@"\n\r no phone.length  %@ \n\r", phone);
        return phone;
    }

    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regular
                                                                           options:NSRegularExpressionAllowCommentsAndWhitespace
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:phone
                                                       options:0
                                                         range:NSMakeRange(0, [phone length])
                                                  withTemplate:@""];
    
    DDLogInfo(@"\n\r is parsed Regular result  %@ \n\r", result);
    
    if (phone.length == result.length) {
        if (phone.length > LIMIT_NUM){
            return kSchemeTel;
        }else{
            return kSchemeSip;
        }
    }else{
        return  kSchemeSip;
    }
}

- (BOOL) parsedHistory:(NSManagedObject *)object {
  
    CallHistoryType *history = (CallHistoryType *)object;
    
    self.isAON = @(NO);
    self.uri = nil;
    self.type = nil;
    self.date = nil;
    self.displayName = nil;
    self.vcard = nil;
    self.duration = nil;
    self.textDateDuration = nil;
    
    NSString *uri = nil;
    if ([history.schema isEqualToString:kSchemeSip]) {
        uri = history.uri;
    }else{
        uri = [Tools.shared scannerTel:history.uri];
    }

    [self formateDeteAndDuration:history.time duration:history.duration];
    return YES;
}

- (void) formateDeteAndDuration:(NSDate *)time duration:(NSNumber *)duration{
    
    static NSDateFormatter * todayFormatter = nil;
    if( todayFormatter == nil ){
        todayFormatter = [NSDateFormatter new];
        todayFormatter.timeStyle = NSDateFormatterShortStyle;
        todayFormatter.dateStyle = NSDateFormatterNoStyle;
    }
    
    static NSDateFormatter * yesterdayFormatter = nil;
    if( yesterdayFormatter == nil){
        yesterdayFormatter = [NSDateFormatter new];
        yesterdayFormatter.timeStyle = NSDateFormatterShortStyle;
        yesterdayFormatter.dateStyle = NSDateFormatterShortStyle;
        yesterdayFormatter.doesRelativeDateFormatting = YES;
    }
    
    static NSDateFormatter * genericFormatter = nil;
    if( genericFormatter == nil ){
        genericFormatter = [NSDateFormatter new];
        genericFormatter.dateFormat = [NSDateFormatter dateFormatFromTemplate:@"dMMM HH:mm" options:0 locale:[NSLocale currentLocale]];
    }
    
    NSDateFormatter * dateFormatter = genericFormatter;
    if( [time isToday]){
        dateFormatter = todayFormatter;
    }else if ( [time isYesterday] ){
        dateFormatter = yesterdayFormatter;
    }
    
    NSTimeInterval  curDuration = [duration floatValue];
    if( curDuration > 0){
        NSString * timeUnit = NSLocalizedString(@"min", @"Short name for minutes") ;
        if( curDuration/60 < 1 ){
            timeUnit = NSLocalizedString(@"sec", @"Short name for seconds") ;
        }else
            curDuration = curDuration/60;
        DDLogInfo(@"duration: %ld %@", (long) round( curDuration ), timeUnit);
        self.textDateDuration = [NSString stringWithFormat:@" %ld %@ | %@ ",
                                 (long) round( curDuration ),
                                 timeUnit,[dateFormatter stringFromDate:time]];
    }else{
        self.textDateDuration = [dateFormatter stringFromDate:time];
    }

}

- (BOOL) parsedCallHistory:(NSDictionary *)callDic {
    if (!callDic) return NO;
    
    self.isAON = @(NO);
    self.uri = nil;
    self.type = nil;
    self.date = nil;
    self.displayName = nil;
    self.vcard = nil;
    self.duration = nil;
    self.textDateDuration = nil;
    NSString *curentURI = nil;
    NSString* curNumber = nil;
    NSString *uri = nil;
    curentURI = callDic[kCallDictionaryRemoteURI];
    curNumber = callDic[kCallerNumber];
    if ([callDic[kCallDictionaryDirection] isEqualToString:@"incoming"]) {
        
        self.isAON = @(YES);
        uri = callDic[kCallDictionaryRemoteURI];
        ParsedUri * parsed = [uri parseUri];
        if (parsed) {
            self.uri = parsed.normalized;
            
            // display name can return @"", in this case display phone number
            if (parsed.displayName.length > 0) {
                self.displayName = parsed.displayName;
            }
            else {
                self.displayName = curNumber;
            }
            
            
        }else{
            self.schema = callDic[kCallDictionaryScheme];
            self.displayName = [self.schema hasPrefix:@"tel"]? callDic[kCallerNumber]:callDic[kCallerName];
            
        }
        
        
        // SipCallStateDisconnected
        if([callDic[kCallDictionaryDialogState] isEqualToString:@"failed"]){
            self.type = kHistoryTypeMissed;
            [[NSNotificationCenter defaultCenter] postNotificationName:kMissedCall object:nil];
        }else{
            self.type = kHistoryTypeIn;
        }
        
        
        DDLogInfo(@"\n \n Regular curentURI result  %@ \n \n -", curentURI);
        DDLogInfo(@"\n display name : %@ \n  curentURI  %@ \n \n -", _displayName, curentURI);
        
    }else if ([callDic[kCallDictionaryDirection] isEqualToString:@"outgoing"]) {
        curentURI = callDic[kCallDictionaryRemoteURI];
        self.displayName =  [self.schema hasPrefix:@"tel"]? callDic[kCallerNumber]:callDic[kCallerName];
        curentURI = callDic[kCallDictionaryRemoteURI];
        curNumber = callDic[kCallerNumber];
        self.isAON = @(YES);
        uri = callDic[kCallDictionaryRemoteURI];
        
        ParsedUri * parsed = [uri parseUri];
        if (parsed) {
            self.uri = parsed.normalized;
            self.displayName = parsed.displayName;
        }else{
            self.schema = callDic[kCallDictionaryScheme];
            self.displayName = [self.schema hasPrefix:@"tel"]? callDic[kCallerNumber]:callDic[kCallerName];
            
        }
        
        if([callDic[kCallDictionaryDialogState] isEqualToString:@"failed"]){
            self.type = kHistoryTypeFailed;
        }else{
            self.type = kHistoryTypeOut;
        }
    }
    
    self.date = nil;
    self.date = callDic[kCallDictionaryConnectTime];
    if (!self.date)
        self.date = [NSDate date];
    self.duration = @([[NSDate date] timeIntervalSinceDate:self.date]);
    
    if (!self.uri){
        self.uri = curentURI;
        DDLogInfo(@"\n \n Regular curentURI result  %@ \n \n -", curentURI);
    }
    
    DDLogInfo(@"\n Parsed History \n displayName : %@ \n sheme : %@ \n phone : %@ \n ",self.displayName, self.schema, self.uri);
    if (self.displayName.length != 0 && self.uri.length != 0) {
        return YES;
    }
    return NO;
}


- (NSString *) getName:(NSString *)uri{
    NSArray *array = [uri componentsSeparatedByString:@"@"];
    NSString *name = [array firstObject];
    if ([name hasPrefix:@"sip:"]) {
        name = [name  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
    }
    
    return name;
}

- (BOOL) parsedCallDictionary:(NSDictionary *)callDic {
    
    if (!callDic) return NO;
    
    self.isAON = @(NO);
    self.uri = nil;
    self.type = nil;
    self.date = nil;
    self.displayName = nil;
    self.vcard = nil;
    self.duration = nil;
    self.textDateDuration = nil;
    
    if ([callDic[kCallDictionaryDirection] isEqualToString:@"incoming"]) {
        self.incoming = YES;
        if([callDic[kCallDictionaryDialogState] isEqualToString:@"failed"]){
            self.type = kHistoryTypeMissed;
            [[NSNotificationCenter defaultCenter] postNotificationName:kMissedCall object:nil];
        }else{
            self.type = kHistoryTypeIn;
        }
    }else if ([callDic[kCallDictionaryDirection] isEqualToString:@"outgoing"]) {
        self.incoming = NO;
        self.uri = callDic[kCallDictionaryRemoteURI];
        if([callDic[kCallDictionaryDialogState] isEqualToString:@"failed"]){
            self.type = kHistoryTypeFailed;
        }else{
            self.type = kHistoryTypeOut;
        }
    }
    
    
    self.date = callDic[kCallDictionaryConnectTime];
    if (!self.date) self.date = [NSDate date];
    self.duration = @([[NSDate date] timeIntervalSinceDate:self.date]);
    
     _schema = callDic[kCallDictionaryScheme];
    NSString *uri = callDic[kCallDictionaryCallerRemoteURI];
    if (!_schema) {
        [self parsedUriFoType:uri];
    }
    NSString *phone = callDic[kCallerNumber];
   
    Vcard *vcard = nil;
    if ([_schema isEqualToString:kSchemeTel]) {
        
        NSString *tel = [NSString stringWithFormat:@"tel:%@",phone];
        vcard =  [[DBManager sharedManager] findNumberByUri:tel];
        if (vcard) {
            self.displayName = vcard.fullName;
            self.displayAddress = [NSString stringWithFormat:@"%@ \n (%@)",  [Tools.shared phoneFormat:phone], NSLocalizedString(@"Number", @"Number")];
            self.callKitUri = phone;
        }else{
            self.displayName = phone;
            self.displayAddress = [NSString stringWithFormat:@"%@ \n (%@)",  [Tools.shared phoneFormat:phone], NSLocalizedString(@"Number", @"Number")];
            self.callKitUri = phone;
        }
    }else if ([_schema isEqualToString:kSchemaExt]) {
        NSString *tel = [NSString stringWithFormat:@"tel:%@",phone];
        
        vcard =  [[DBManager sharedManager] findNumberByUri:tel];
        if (vcard) {
            self.displayName = vcard.fullName;
            self.displayAddress = [NSString stringWithFormat:@"%@ \n (%@)", phone, NSLocalizedString(@"InnerCall", @"InnerCall")];
            self.callKitUri = phone;
        }
        else {
            NSString* tel = callDic[kCallDictionaryRemoteURI];
            
            vcard =  [[DBManager sharedManager] findNumberByUri:tel];
            if (vcard) {
                self.displayName = vcard.fullName;
                self.displayAddress = [NSString stringWithFormat:@"%@ \n (%@)", phone, NSLocalizedString(@"InnerCall", @"InnerCall")];
                self.callKitUri = phone;
            }
            else {
                
                self.displayName = phone;
                self.displayAddress = [NSString stringWithFormat:@"%@ \n (%@)", phone, NSLocalizedString(@"InnerCall", @"InnerCall")];
                self.callKitUri = phone;
                
            }
        }
    }else  if ([_schema isEqualToString:kSchemeSip]) {
        NSString *tel = [NSString stringWithFormat:@"sip:%@",uri];
        vcard =  [[DBManager sharedManager] findNumberByUri:tel];
        if (vcard) {
            [self setDisplayName:vcard.fullName];
            [self setDisplayAddress:[NSString stringWithFormat:@"%@ \n (%@)", phone, NSLocalizedString(_schema, @"Subtype representation")]];
            self.callKitUri = uri;
        }else{
            if (!self.displayName.length) [self setDisplayName:phone];
            [self setDisplayAddress:[NSString stringWithFormat:@"%@ \n (%@)",uri, NSLocalizedString(_schema, @"Subtype representation")]];
            self.callKitUri = uri;
        }
    }
    
    self.hashStreamVideo = [callDic[@"HasStreamVideo"] boolValue];
    DDLogInfo(@"\n\r displayName : %@ \n sheme : %@ \n phone : %@ \n\r",self.displayName, self.schema, phone);

    return self.displayName.length != 0;
}

- (void) parsedDisplayNameAndURI:(NSString *)schema {
    
    //CallHistoryType *history = nil;
    Vcard *vcard = nil;
    NumberType *numberType = nil;
    NSString *number = nil;
    if ([schema isEqualToString:kSchemeTel]) {
        number = [NSString stringWithFormat:@"%@",[[Tools shared] scannerPhone:self.phoneNumber]];
        vcard = [[DBManager sharedManager] findNumberByUri:number];
        self.uri = self.phoneNumber;
    }else if ([schema isEqualToString:kSchemaExt]) {
        number = self.extNumber; //[NSString stringWithFormat:@"%@",[[Tools shared] scannerPhone:self.extNumber]];
        vcard = [[DBManager sharedManager] findNumberByUri:number];
        self.uri = [[Tools shared] scannerPhone:self.extNumber]; // self.extNumber;
    }else{
        if ([self.sipUri hasPrefix:@"sip:"]) {
            number = [self.sipUri stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
        }
        numberType = [[DBManager sharedManager] findNumberUri:self.sipUri];
        vcard = numberType.contact;
        self.uri = self.sipUri;
        //history = [[AppDelegate shared].database historyGetDisplayName:self.sipUri];
    }
    
    if (vcard) {
        self.displayName = vcard.fullName;
        self.schema = schema;
        self.isAON = @(YES);
        self.uuid = [[NSUUID alloc]initWithUUIDString:vcard.identifier];
        
        /* User avatar  */
        NSData *file = vcard.imageData;
        if (file){
            self.image = [UIImage imageWithData:file];
        }
        
        if ([schema isEqualToString:kSchemeSip]){
            self.uri = self.sipUri;
        }
        
    }else{
        self.isAON = @(NO);
        if ([schema isEqualToString:kSchemeTel]) {
            self.displayName = self.phoneNumber;
            //self.uri = @"";
            self.schema = schema;
        }else if ([schema isEqualToString:kSchemaExt]) {
            self.displayName = [[Tools shared] scannerPhone:self.extNumber];
            //self.uri = @"Internal call)"; //@"(Внутренний вызов)";//history ? history.displayName : @"Вызов Аллё";
            self.schema = schema;
        }else{
            if (![self.displayName length])
            //self.displayName = history ? history.displayName : self.sipUri;
            //self.uri = @"(Sip-call)";//@"";
            self.schema = schema;
        }
    }
}

@end

@interface ParsedUri () {
    uri_data_t data;
}
@property (nonatomic) uri_data_t data;

@property (nonatomic) NSString *displayName;
@property (nonatomic) NSString *username;
@property (nonatomic) NSString *phoneNumber;
@property (nonatomic) NSString *withoutDisplayName;
@property (nonatomic) NSString *hostname;
@property (nonatomic) NSString *number;
@property (nonatomic) NSString * AOR; //AOR "example" <sip:username@hostname.com> -> username@hostname.com
@property (nonatomic) NSString * normalized; // "example" <sip:username@hostname.com> ->

@end

@implementation NSString (URIParser)

- (NSString *) parsedSchema:(const char *)value  {
    
    NSString *phone = [NSString stringWithFormat:@"%s", value];
    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regular
                                                                           options:NSRegularExpressionAllowCommentsAndWhitespace
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:phone
                                                       options:0
                                                         range:NSMakeRange(0, [phone length])
                                                  withTemplate:@""];
    if (phone.length == result.length) {
        return kSchemeTel;
    }else{
        
        return  kSchemeSip;
    }
}

- (BOOL) parseUri:(NSString *)uri {
    if ([uri hasPrefix:kSchemeSip]) {
        return YES;
    }else if ([uri hasPrefix:kSchemeTel]) {
        return YES;
    }
    return NO;
}

- (BOOL) parseUri:(const char *) in out:(uri_data_t *) out{
    
    NSString *current = nil;
    NSString *value = [NSString stringWithFormat:@"%s",in];
    NSArray *displayNameAndUri = [value componentsSeparatedByString:@"<"];
    // @""
    // "<sip:74952491104@sAPI04.14.rt.ru>"
    
    current = [displayNameAndUri.lastObject stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"<>"]];
    //DDLogDebug(@"\n\n\n   %@  \n in -> %s \n current -> %@ \n", NSStringFromSelector(_cmd), in, current);
    
    NSString *AOR = current;
    if (current) {
        if ([current hasPrefix:kSchemeTel])
            AOR = [current  stringByReplacingOccurrencesOfString:@"tel:" withString:@""];
        else if ([current hasPrefix:kSchemeSip])
            AOR = [current  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
    }
    
    NSArray *arr = [AOR componentsSeparatedByString:@"@"];
    NSString *hostname = arr.lastObject;
    NSString *username = arr.firstObject;
    
    NSString * schema = [self parsedSchema:username.UTF8String];
    if([schema isEqualToString:kSchemeSip]){
        out->sip_scheme = URI_SCHEME_SIP;
        out->schema = schema.UTF8String;
        out->number = username.UTF8String;

    }else if([schema isEqualToString:kSchemeTel]){
        out->sip_scheme = URI_SCHEME_TEL;
        out->schema = schema.UTF8String;
        out->number = username.UTF8String;
    }
    
    NSString *dn = nil;
    if (displayNameAndUri.count >= 2)
        dn = [displayNameAndUri.firstObject stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"\"\""]];
    

    out->username = username.UTF8String;
    out->displayName = (displayNameAndUri.count >=2 ? dn.UTF8String : username.UTF8String);
    out->hostname = hostname.UTF8String;
    out->uri = current.UTF8String;
    out->AOR = AOR.UTF8String;
    out->normalized = current.UTF8String;
    
    
    
    return [self parseUri:current];
}

- (ParsedUri *) parseUri {
    //NSLog(@"\n\n\n   %@  \n\n\n  ", NSStringFromSelector(_cmd));
    
    uri_data_t out;
    if( [self parseUri:[self UTF8String] out:&out]){
        ParsedUri * parsed = [ParsedUri new];
        parsed.data = out;
        return parsed;
    }else{
        return nil;
    }
}


- (NSString *)cleanCharFrom:(NSString *)string {
    // Sometimes a number has a country code and the leading zero for the local area code. When cleaning the number, we keep the country code and strip out the leading area code.
    string = [string stringByReplacingOccurrencesOfString:@"(0)" withString:@""];
    string = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = [[string componentsSeparatedByCharactersInSet:[[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet]] componentsJoinedByString:@""];
    return [string isEqualToString:@""] ? nil : string;
}

- (NSString *) phone {
    return [Tools.shared phoneFormat:[Tools.shared scannerTel:self] brackets:YES];
}

- (NSString *)  phoneNumber {
    return [Tools.shared scannerTel:self];
}

- (NSString *) humanReadableURI{
    ParsedUri * parsed = [self parseUri];
    if( !parsed) return self;
    else
    {
        if( [[parsed scheme] isEqualToString: kSchemeTel])
        {
            return [[Tools shared] phoneFormat:parsed.number brackets:YES];
        }
        else
        {
            if( [parsed.username length] && [parsed.username hasLetters] == NO)
            {
                return [[Tools shared] phoneFormat: parsed.username brackets:YES];
            }
            /* AOR */
            return [parsed AOR];
        }
    }
}


- (NSString *) strippedDigits {
    
    NSString * number = [self humanReadableURI];
    if( number && [number hasLetters]==NO)
    {
        NSScanner * s = [NSScanner scannerWithString: number];
        NSCharacterSet * digits = [NSCharacterSet characterSetWithCharactersInString:@"0123456789*#"];
        NSMutableString * strippedString = [NSMutableString stringWithCapacity: number.length];
        while( NO == [s isAtEnd])
        {
            NSString * b = nil;
            if( [s scanCharactersFromSet: digits intoString: &b])
            {
                [strippedString appendString: b];
            }
            else
                s.scanLocation ++;
        }
        return strippedString;
    }
    return nil;
}

- (BOOL) hasLetters{
    //NSLog(@"\n\n\n   %@  -> %@\n\n\n  ", NSStringFromSelector(_cmd), self);
    return [self rangeOfCharacterFromSet:[NSCharacterSet letterCharacterSet]].location!=NSNotFound;
}

@end

/******************************************** end string *******************************************************************************************************************/

@implementation ParsedUri
@synthesize data = data;

- (void) setScheme:(NSString *)value{
    
}

- (NSString *) scheme{
    return  [NSString stringWithFormat:@"%s", data.schema];
}

- (NSString *) displayName{
    return  [NSString stringWithFormat:@"%s", data.displayName];
}

- (NSString *) normalized {
    return [NSString stringWithFormat:@"%s",data.normalized];
}

- (NSString *) username{
    
    NSString *u =  [NSString stringWithFormat:@"%s",data.uri];
    if (u) {
        if( data.sip_scheme == URI_SCHEME_TEL)
            _username =  [NSString stringWithFormat:@"%s",data.number];
        else if( data.sip_scheme == URI_SCHEME_SIP)
            _username =  [NSString stringWithFormat:@"%s",data.username];
        else
            _username = @"";
    }else{
        _username = @"";
    }
    return _username;
}

- (NSString *) hostname{
    if( data.sip_scheme == URI_SCHEME_SIP)
        return [NSString stringWithFormat:@"%s", data.hostname];
    return nil;
}


- (NSString *) number{
    return [NSString stringWithFormat:@"%s",data.number];
}

- (NSString *) AOR {
    return [NSString stringWithFormat:@"%s", (data.AOR)];
}

- (NSString *) withoutDisplayName {
    
    return  [NSString stringWithFormat:@"%s", data.displayName];
}

- (NSString *) correctedURIForDomain: (NSString *) domain
{
    return  [NSString stringWithFormat:@"%s", data.hostname];
}

- (NSString *) contactNameForDomain: (NSString *) domain {
    
    return  [NSString stringWithFormat:@"%s", data.hostname];
    
}

@end
