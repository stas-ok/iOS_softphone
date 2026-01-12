//
//  SettingsAdapter.m
//  softphone
//
//  Created by Anton Shavarin on 03/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SettingsAdapter.h"

@implementation SettingsAdapter

+ (SettingsAdapter*) sharedAdapter {
    static SettingsAdapter *sharedAdapter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedAdapter = [[SettingsAdapter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedAdapter;
}

- (void) fillAccountModelWithData: (AccountModel*) model {
    model.login = [SettingsManager.sharedSettingsManager AccountSipLogin] ;
    model.domain = [SettingsManager.sharedSettingsManager AccountSipDomain];
    model.password = [SettingsManager.sharedSettingsManager AccountSipPassword];
    model.sipPort = [SettingsManager.sharedSettingsManager AccountSipPort];
    model.sipTransport = [SettingsManager.sharedSettingsManager AccountSipTransport];
    model.sipExpiry = [SettingsManager.sharedSettingsManager AccountSipExpiry];
}

- (void) fillSettingsStoreWithAccountModel: (AccountModel*) model {
    [SettingsManager.sharedSettingsManager saveParameter:kEncryptedAccountSipAccount withValue:model.login];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipDomain withValue:model.domain];
    [SettingsManager.sharedSettingsManager saveParameter:kEncryptedAccountSipPassword withValue:model.password];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipTransport withValue:model.sipTransport];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipPort withValue:model.sipPort];
    [SettingsManager.sharedSettingsManager saveParameter:kAccountSipExpiry withValue:model.sipExpiry];
    [SettingsManager.sharedSettingsManager saveSettings];
}

@end
