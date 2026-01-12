//
//  DBHelper.m
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "DBAdapter.h"

@implementation DBAdapter

+ (instancetype)sharedAdapter {
    static DBAdapter *sharedAdapter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedAdapter = [[DBAdapter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedAdapter;
}

- (NSMutableDictionary*) createAccountDictionaryFromAccountSip: (AccountSIP*) accountSip {
    NSMutableDictionary *accountDic = [NSMutableDictionary new];
    accountDic[kAccountSipDomain] = accountSip.hostname;
    accountDic[kEncryptedAccountSipAccount] = accountSip.username;
    accountDic[kEncryptedAccountSipPassword] = accountSip.password;
    accountDic[kAccountSipPort] = accountSip.port;
    accountDic[kAccountSipTransport] = accountSip.transport;
    accountDic[kAccountSipExpiry] = accountSip.expires;
    
    return accountDic;
}

- (void) fillVCardWithData: (Vcard*) vcard fromModel: (VcardModel*) card andIndex: (NSUInteger) index {
    // data from Model goes here
    vcard.kind = card.kind;
    vcard.fullName =  card.fullName;
    
    if (![card.kind isEqualToString: kVcardKindGroup]) {
        vcard.uid = card.uid;
    }
    else {
        vcard.identifier = card.uid;
    }
    
    vcard.categories = card.categories;
    vcard.imppUri = card.imppUri;
    // email not needed
    //            vcard.email = card.email;
    
    // additional data
    vcard.index = @(index++);
    vcard.isLocal = @(NO);
    vcard.updateDate = [NSDate date];
}

- (VcardModel*) getVCardModel: (Vcard*) vcard {
    VcardModel* resultModel = [[VcardModel alloc] init];
    // data from Model goes here
    resultModel.kind = vcard.kind;
    resultModel.fullName =  vcard.fullName;
    
    if (![vcard.kind isEqualToString: kVcardKindGroup]) {
        resultModel.uid = vcard.uid;
    }
    else {
        resultModel.uid = vcard.identifier;
    }
    
    resultModel.categories = vcard.categories;
    resultModel.imppUri = vcard.imppUri;
    
    return resultModel;
}

- (void) fillVCardWithData: (IndividualType*) vcard fromCNContact: (CNContact*) contact withRecordId:(int)recordID {
    
    NSString * identifier = contact.identifier;
    
    vcard.recordID = @(recordID);
    vcard.identifier = identifier;
    vcard.categories = kMobileContactType;
    
    NSString * firstName =  contact.givenName;
    NSString * lastName  =  contact.familyName;
    NSString * fullName = [firstName length] ?
    [NSString stringWithFormat:@"%@ %@", contact.givenName, contact.familyName] :
    [NSString stringWithFormat:@"%@",contact.familyName];
    NSString * organization = contact.organizationName;
    NSData  * imageData = contact.imageData;
    NSData  * thumbnailImageData = contact.thumbnailImageData;
    
    if(![fullName length] && [organization length]){
        fullName = organization;
    }
    
    /* overhead */
    NSString *firstChar = [self checkName:fullName];
    
    if (!firstChar.length){
        if (![organization isEqualToString:@""] && [firstChar isEqualToString:@""]){
            firstChar = [[organization substringToIndex:1] uppercaseString];
            if (![fullName length]) fullName = organization;
        }else if ([firstChar isEqualToString:@""]){
//            firstChar = [contactPhones firstObject]; // ? Invalid cast
        }
    }
    
    /**  get user avatar **/
    UIImage *image = [UIImage imageWithData:imageData];
    if (image) {
        vcard.imageData = imageData;
        vcard.thumbnailImageData = thumbnailImageData;
    }
    
    if ([firstChar length]>1){
        firstChar = [[firstChar substringToIndex:1] uppercaseString];
    }
    
    if (!firstChar.length) {
        // DDLogDebug(@"No firstChar in %@", fullName);
    }else if (firstChar.length == 0){
        // DDLogDebug(@"No firstChar in %@", fullName);
    }else{
        // // DDLogDebug(@" firstChar %@ in %@ recordID %d", firstChar, fullName, recordID);
    }
    
    vcard.uid = identifier;
    vcard.kind = kVcardKindIndividual;
    vcard.firstName = firstName;
    vcard.lastName = lastName;
    vcard.fullName = fullName;
    vcard.searchName = [fullName lowercaseString];
    vcard.organization = organization;
    vcard.isSync = @YES;
    vcard.overhead = [firstChar capitalizedString];
}

- (void) fillTelNumberWithData: (NumberType*) number fromNumberModel: (NumberTypeModel*) telnumber withIndex: (NSUInteger) index andVCard:(Vcard *)vcard {
    number.type = telnumber.type;
    number.uri = telnumber.uri;
    number.contact = vcard;
    number.index = @(index++);
    number.update = [NSDate date];
}

- (void) fillTelNumberWithData: (NumberType*) number fromCNContact:(CNContact *)contact forVCard:(Vcard *)vcard withUri:(NSString *)uri {
    if (number){
        if(![vcard.fullName length]){
            vcard.fullName = [[Tools shared] phoneFormat:uri];
        }
        
        CNLabeledValue *phoneNumberValue = [contact.phoneNumbers objectAtIndex:0];
        NSString *label = phoneNumberValue.label;
        label = [CNLabeledValue localizedStringForLabel:label];
        // // DDLogDebug(@"Phone Label: %@",label); //Logs value like _$!<Home>!$_
        NSString *searchUri = [[Tools shared] scannerPhone:uri];
        number.schema = kSchemeTel;
        number.searchUri = searchUri;
        number.uri = uri;
        number.type = [label length] ? label : kPhoneTypeVoice;
        number.contact = vcard;
    }
}

- (Vcard*) findExistingRecordInList: (NSArray<Vcard*>*) existingVcards andModel:(VcardModel *)card {
    Vcard* vcard;
    
    for( Vcard * v in existingVcards )
    {
        if ([card.kind isEqualToString:kVcardKindGroup]) {
            if( [v.kind isEqualToString: kVcardKindGroup ] &&
               [v.fullName isEqualToString: card.fullName] )
            {
                vcard = v;
                break;
            }
        }
        else {
            if( [v.kind isEqualToString: card.kind] &&
               [v.uid isEqualToString: card.uid])
            {
                vcard = v;
                break;
            }
        }
    }

    return vcard;
}

- (void) fillMessageType: (MessageType*) message withText:(NSString *)text conversation:(id)conversation andStatus:(BOOL)status {
    
    message.date = [NSDate date];
    message.text = text;
    message.conversation = conversation;
    
    if (status) {
        message.incoming = @(YES);
        message.isNew = @(YES);
        message.deliverStatus = kDeliverStatusOk;
    }
    else {
        message.incoming = @(NO);
        message.isNew = @(NO);
        message.deliverStatus = kDeliverStatusFail;
    }
}

- (void) fillOutgoingMessage: (MessageType*) message withText:(NSString *)text conversation:(ConversationType *)conversation andMessageID:(uint32_t)msgID {
    
    message.date = [NSDate date];
    message.incoming = @(NO);
    message.isNew = @(NO);
    message.msgID = @(msgID);
    message.text = text;
    message.conversation = conversation;
}

- (void) fillAccountSIP: (AccountSIP*) accountSIP fromDictionary: (NSDictionary*) accountDic {
    accountSIP.creationDate = [NSDate date];
    accountSIP.displayname = accountDic[kEncryptedAccountSipAccount];
    accountSIP.hostname = accountDic[kAccountSipDomain];
    accountSIP.username = accountDic[kEncryptedAccountSipAccount];
    accountSIP.password = accountDic[kEncryptedAccountSipPassword];
    accountSIP.port = @([accountDic[kAccountSipPort] intValue]);
    accountSIP.transport = accountDic[kAccountSipTransport];
    accountSIP.expires = @([accountDic[kAccountSipExpiry] intValue]);
}

#pragma mark - Contacts
- (NumberType *) findOrCreateNumberWithURI:(NSString *)uri  inSet:(NSSet *)numbers {
    for( NumberType * number in numbers) {
        if( [number.uri isEqualToString: uri]){
            number.update = [NSDate date];
            return number;
        }
    }
    NumberType * number = [NSEntityDescription insertNewObjectForEntityForName:kNumberTypeEntityName
                                                        inManagedObjectContext:DBManager.sharedManager.moc];
    if (number) {
        number.update = [NSDate date];
    }else{
        DDLogDebug(@"\n Not get or set ???))) number \n");
    }
    return number;
}

// private
- (NSString *) checkName:(NSString *)name {
    NSString *string = name;
    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"[^a-z A-Z а-я А-Я 0-9]"
                                                                           options:NSRegularExpressionAnchorsMatchLines
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:string
                                                       options:0
                                                         range:NSMakeRange(0, [string length])
                                                  withTemplate:@""];
    return result;
}


@end
