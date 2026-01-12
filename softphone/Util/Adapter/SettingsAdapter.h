//
//  SettingsAdapter.h
//  softphone
//
//  Created by Anton Shavarin on 03/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AccountModel.h"

@interface SettingsAdapter : NSObject

+ (SettingsAdapter*) sharedAdapter;
- (void) fillAccountModelWithData: (AccountModel*) model;
- (void) fillSettingsStoreWithAccountModel: (AccountModel*) model;

@end
