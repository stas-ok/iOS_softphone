//
//  DBHelper.h
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <Contacts/Contacts.h>
#import "VcardModel.h"
#import "Vcard.h"
#import "NumberTypeModel.h"
#import "NumberType.h"
#import "MessageType.h"
#import "AccountSIP.h"
#import "IndividualType.h"

@interface DBAdapter : NSObject

+ (instancetype)sharedAdapter;

- (NSMutableDictionary*) createAccountDictionaryFromAccountSip: (AccountSIP*) accountSip;
- (void) fillVCardWithData: (Vcard*) vcard fromModel: (VcardModel*) card andIndex: (NSUInteger) index;
- (void) fillVCardWithData: (IndividualType*) vcard fromCNContact: (CNContact*) contact withRecordId: (int) recordID;
- (void) fillTelNumberWithData: (NumberType*) number fromNumberModel: (NumberTypeModel*) telnumber withIndex: (NSUInteger) index andVCard: (Vcard*) vcard;
- (void) fillTelNumberWithData: (NumberType*) number fromCNContact: (CNContact*) contact forVCard: (Vcard*) vcard withUri: (NSString*) uri;
- (Vcard*) findExistingRecordInList: (NSArray<Vcard*>*) existingVcards andModel: (VcardModel*) card;
- (void) fillMessageType: (MessageType*) message withText: (NSString*) text conversation: (ConversationType*) conversation andStatus: (BOOL) status;
- (void) fillOutgoingMessage: (MessageType*) message withText: (NSString*) text conversation: (ConversationType*) conversation andMessageID: (uint32_t) msgID;
- (void) fillAccountSIP: (AccountSIP*) accountSIP fromDictionary: (NSDictionary*) accountDic;
- (VcardModel*) getVCardModel: (Vcard*) vcard;

#pragma mark - Contacts
- (NumberType *) findOrCreateNumberWithURI:(NSString *)uri  inSet:(NSSet *)numbers;

@end
