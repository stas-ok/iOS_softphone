//
//  AccountSIP+CoreDataProperties.h
//  alle-ios
//
//  Created by Stas Okunskiy on 26.08.16.
//  Copyright © 2016 Stas Okunskiy "Svetets". All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

#import "AccountSIP.h"

NS_ASSUME_NONNULL_BEGIN

@interface AccountSIP (CoreDataProperties)

@property (nullable, nonatomic, retain) NSDate   *creationDate;
@property (nullable, nonatomic, retain) NSString *displayname;
@property (nullable, nonatomic, retain) NSNumber *expires;
@property (nullable, nonatomic, retain) NSString *hostname;
@property (nullable, nonatomic, retain) NSNumber *ice;
@property (nullable, nonatomic, retain) NSString *password;
@property (nullable, nonatomic, retain) NSNumber *port;
@property (nullable, nonatomic, retain) NSNumber *srtp;
@property (nullable, nonatomic, retain) NSString *transport;
@property (nullable, nonatomic, retain) NSNumber *turn;
@property (nullable, nonatomic, retain) NSString *turnHostname;
@property (nullable, nonatomic, retain) NSString *turnPassword;
@property (nullable, nonatomic, retain) NSString *turnUsername;
@property (nullable, nonatomic, retain) NSString *username;
@property (nullable, nonatomic, retain) NSData   *avatar;
@property (nullable, nonatomic, retain) NSDate   *lastUpdateAvatar;

@end

NS_ASSUME_NONNULL_END
