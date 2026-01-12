//
//  TabBarController.h
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SettingsManager.h"
#import "SettingsTableViewController.h"

enum TabIndicies
{
    ContactsViewControllerIndex = 0,
    DialerViewControllerIndex= 1,
    HistoryViewControllerIndex = 2,
    //    ConversationViewControllerIndex = 3,
    SettingsViewControllerIndex = 3
};

 
enum AlertTypeError {
    InvalidCredentials, // 0
    NetworkError,       // 1
    WrongUserAgent,     // 2
    RegDuplicate,       // 3
    Status_401 = 401, // PJSIP_SC_UNAUTHORIZED 4
    Status_403 = 403, // PJSIP_SC_FORBIDDEN 5
    Status_404 = 404, // PJSIP_SC_NOT_FOUND 6
    Status_408 = 408, // PJSIP_SC_REQUEST_TIMEOUT 7
    Status_502 = 502  // PJSIP_SC_BAD_GATEWAY 8
};

@interface TabBarController : UITabBarController
@property (weak, nonatomic) IBOutlet UITabBar *mainTabBar;
- (BOOL)tabBarController:(UITabBarController *)ptabBarController shouldSelectViewController:(UIViewController *)pviewController;

@end
