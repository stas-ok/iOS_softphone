//
//  ImppHelper.h
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@class ImppHelper;
@protocol ImppContactsDelegate <NSObject>
@optional
- (void) imppHelper: (ImppHelper *) imppHelper didChangeContacts: (NSSet *) contacts;
- (void) imppHelper: (ImppHelper *) imppHelper didChangeOnlineContacts: (NSArray *) onlineContacts;
- (void) imppHelper: (ImppHelper *) imppHelper didChangeStatus: (NSDictionary *) imppDictionary;
@end


@interface ImppHelper : NSObject
/* contacts for presence tracking */
@property (nonatomic, strong, readonly) NSArray * onlineContacts;
@property (nonatomic, strong, readonly) NSArray * filteredOnlineContacts;
@property(nonatomic, assign) id< ImppContactsDelegate > delegate;
- (NSSet *) contacts;

- (NSString *) presenceStatusForUri: (NSString *) uri;
- (UIImage *) presenceImageForUri: (NSString *) uri;
- (BOOL) onlineStatusForUri: (NSString *) uri;

/* finds or creates new subscribtion and removes osolete ones */
- (void) createSubscribtion;
/* resets all statuses to unknown */
- (void) destroySubscribtion;
- (void) refreshSubscribtion;


- (NSDictionary *) imppDictionaryForUri: (NSString *) uri;
- (void) onPresenceStatus: (NSString *) presenceStatus forUri: (NSString *) uri;

- (void) filterWithSearchString: (NSString *) searchText;

/* resets all statuses to unknown */
- (void) invalidatePresence;
@end
