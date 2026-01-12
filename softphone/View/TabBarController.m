//
//  TabBarController.m
//
//  Created by Stas Okunskiy on 11.06.2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "TabBarController.h"



@interface TabBarController (){
    BOOL isShowAlert;
}


@end

@implementation TabBarController

- (void) dealloc {
    // [[NSNotificationCenter defaultCenter]  removeObserver: self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self presetLocalisation];

    DDLogDebug(@"\n\n Run voip manager \n\n ");
    if (SettingsManager.sharedSettingsManager.hasCredentials) {

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(accountStatusDidChange:)
                                                     name:kNotificationAccountStatusDidChange
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onShowHistory:)
                                                     name:kShowHistory
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver: self
                                                 selector: @selector(onSubscriptionLimitReached:)
                                                     name:kNotificationSubscriptionsLimitReached
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(accountStatusProblem:)
                                                     name:kNotificationAccountStatusProblem
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(onNetworkStatusDidChange:)
                                                     name:kNetworkStatus
                                                   object:nil];
        
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(didBecomeActive:)
                                                     name:UIApplicationDidBecomeActiveNotification
                                                   object:nil];
         [[NSNotificationCenter defaultCenter] postNotificationName:kRegisterTokenRequest object:[AppDelegate shared]];
    }else{
        self.tabBar.hidden = YES;
        self.navigationItem.leftBarButtonItem = nil;
        self.navigationItem.rightBarButtonItem = nil;
    }
    
    [self presetStyle];
}

- (void) presetStyle {
    [self.mainTabBar setBarTintColor: StyleApp.navigationColor];
    [self.mainTabBar setTintColor:StyleApp.defaultTextColor];
}

- (void) presetLocalisation {
    [[self.tabBar.items objectAtIndex:0] setTitle:NSLocalizedString(@"Contacts", @"Contacts")];
    [[self.tabBar.items objectAtIndex:1] setTitle:NSLocalizedString(@"Dialer", @"Dialer")];
    [[self.tabBar.items objectAtIndex:2] setTitle:NSLocalizedString(@"History", @"History")];
    [[self.tabBar.items objectAtIndex:3] setTitle:NSLocalizedString(@"Settings", @"Settings")];
}

- (void) didBecomeActive:(NSNotification *)notification{
    UITabBarItem *item = self.tabBar.selectedItem;
    UITabBarItem *itemHistory = [self.tabBar.items objectAtIndex:2];
    
    if ([item isEqual:itemHistory]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                     (int64_t)(5 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
                           NSInteger count = [[UIApplication sharedApplication] applicationIconBadgeNumber];
                           if (count > 0) {
                               [item setBadgeValue:nil];
                               [[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
                           }
                       });
    }
    
}

- (void) statusAccoundDidChange:(NSNotification *) notification {
    NSDictionary *dicStatus = notification.object;
    DDLogDebug(@"\n\r AccountStatus : %@ \n\r",dicStatus);
    
}

- (void) accountStatusDidChange:(NSNotification *)notification{
    DDLogDebug(@"\n\r tab view notification : %@ \n\r", notification);
}

- (void) onNetworkStatusDidChange:(NSNotification *)notification{
    DDLogDebug(@"\n\r tab view onNetworkStatusDidChange \n notification : %@ \n\r", notification);
    NSDictionary *dic = notification.object;
    NSUInteger statusNetwork = [dic[@"StatusNetworkCode"] integerValue];
    if (statusNetwork == 0) {
        NSString * title = NSLocalizedString(@"Registration failure", @"Registration failure");
        [self showAlert:NSLocalizedString(@"Network connection is not available.", @"No network warning")
              withTitle:title
                buttons:@[NSLocalizedString(@"OK", nil)]];
    }
}

- (void) accountStatusProblem:(NSNotification *)notification{
    DDLogDebug(@"\n\r tab view notification : %@ \n\r", notification);
    int statusCode= 0;
    
    if ([notification.object isKindOfClass:[NSNotification class]]) {
        NSNotification* notif = (NSNotification*) notification.object;
        NSDictionary *dic = notif.object;
        statusCode = [[dic objectForKey:@"AccountProblemStatusCode"] intValue];
    }
    // this is the old logic
    else {
        NSDictionary *dic = notification.object;
        statusCode = [[dic objectForKey:@"AccountProblemStatusCode"] intValue];
    }
    
    if (statusCode != 0) {
        [self showAlertTypeError:statusCode];
    }
}

- (void) showAlertTypeError:(enum AlertTypeError)type {
    DDLogDebug(@"\n\r tab view type : %u \n\r", type);
    
    NSArray *buttons = nil;
    NSString * title = NSLocalizedString(@"Registration failure", @"Registration failure");
    
    switch (type) {
        case Status_401:
            buttons = @[NSLocalizedString(@"Verify", nil)];
            [self showAlert:NSLocalizedString(@"Authorization error. Check your account settings.", @"Not authorized error warning")
                  withTitle:title
                    buttons:buttons];
            break;
        case Status_403:
            buttons = @[NSLocalizedString(@"OK", nil)];
            [self showAlert:NSLocalizedString(@"Server is temporary unavailable.", @"Server error warning")
                  withTitle:title
                    buttons:buttons];
            break;
        case Status_404:
            buttons = @[NSLocalizedString(@"Verify", nil)];
            [self showAlert:NSLocalizedString(@"User is not found.", @"Server is not found warning")
                  withTitle:title
                    buttons:buttons];
            break;
        case Status_408:
            buttons = @[NSLocalizedString(@"Verify", nil)];
            [self showAlert:NSLocalizedString(@"Request timeout. Can't get responce from server.", @"Server is not found warning")
                  withTitle:title
                    buttons:buttons];
            break;
        case Status_502:
            buttons = @[NSLocalizedString(@"Verify", nil)];
            [self showAlert:NSLocalizedString(@"Request timeout. Can't get responce from server.", @"Server is not found warning")
                  withTitle:title
                    buttons:buttons];
            break;
        default:
            break;
    }
    
    // [myAlert show];
}

#pragma mark - Alert

- (void) showAlert:(NSString *)message{
    NSString * title = NSLocalizedString(@"Registration failure", @"Registration failure");
    
    [self showAlert:message withTitle:title buttons:@[@"Ok"]];
}

- (void) showAlert:(NSString *)message withTitle:(NSString *)title buttons:(NSArray *)buttons {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    for (int i = 0; i < buttons.count; i++) {
        // use __block to prevent "Variable may be uninitialized when captured by block"
        __block UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:[buttons objectAtIndex:i] style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  if ([defaultAction.title isEqualToString:NSLocalizedString(@"Verify", @"Verify")]) {
                                                                      [self showAccountView];
                                                                    }
                                                                  }];
        
        
        [alert addAction:defaultAction];
    }
    
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:[buttons count]?NSLocalizedString(@"Cancel", @"Cancel"):NSLocalizedString(@"OK", nil)
                                                           style:UIAlertActionStyleCancel
                                                         handler:^(UIAlertAction * action) {
                                                             DDLogInfo(@"\n\n Cancel actions show :%@ \n keyCommands : %@ \n\n",alert.actions ,alert.keyCommands);
                                                             
                                                         }];
    
    [alert addAction:cancelAction];
    
    if (!isShowAlert) {
        [self presentViewController:alert animated:YES completion:^{
            DDLogInfo(@"\n\n Completion show alert \n\n");
            self->isShowAlert = YES;
        }];
    }
    
}

- (void) showAccountView {
    [AppDelegate.shared setIsAccountChangeRequired:YES];
    [self setSelectedIndex:3];
}



- (void) onShowHistory:(NSNotification *)notification {
    DDLogDebug(@"\n\r notification : %@ \n bage -> %ld\n\r", notification, (long)UIApplication.sharedApplication.applicationIconBadgeNumber);
    
    NSNumber *isObject = notification.object;
    if (isObject.boolValue) {
        UINavigationController *nc = [self.viewControllers objectAtIndex:HistoryViewControllerIndex];
        [self tabBarController:self shouldSelectViewController:nc];
    }else{
        UITabBarItem *item = [self.tabBar.items objectAtIndex:HistoryViewControllerIndex];
        if (UIApplication.sharedApplication.applicationIconBadgeNumber != 0){
            NSString *count = [NSString stringWithFormat:@"%ld",(long)UIApplication.sharedApplication.applicationIconBadgeNumber];
            [item setBadgeValue:count];
        }else{
            [item setBadgeValue:nil];
        }
    }
}
- (void) onSubscriptionLimitReached:(NSNotification *)notification {
    
    // buttons = @[NSLocalizedString(@"Verify", nil)];
    [self showAlert:NSLocalizedString(@"The maximum amount of presence status subcriptions is reached", nil)
          withTitle:NSLocalizedString(@"Subcriptions Limit Reached", nil)
            buttons:nil];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(3 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
                       self->isShowAlert = NO;
                   });
}

- (void) onCloseDialer:(NSNotification *)notification {
    DDLogDebug(@"\n\r notification : %@ \n\r", notification);
    
    UINavigationController *nc = [self.viewControllers objectAtIndex:HistoryViewControllerIndex];
    [self tabBarController:self shouldSelectViewController:nc];
}

- (BOOL)tabBarController:(UITabBarController *)ptabBarController
shouldSelectViewController:(UIViewController *)pviewController {
    
    if (pviewController == [self.viewControllers objectAtIndex:0]){
        [ptabBarController setSelectedIndex:0];
        return NO;
    }else if (pviewController == [self.viewControllers objectAtIndex:1]){
        [ptabBarController setSelectedIndex:1];
        return NO;
    }else if (pviewController == [self.viewControllers objectAtIndex:2]){
        [ptabBarController setSelectedIndex:2];
        return NO;
    }
    return YES;
}

- (void) tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item {
    
    UITabBarItem *itemHistory = [self.tabBar.items objectAtIndex:2];

    if ([tabBar.selectedItem isEqual:itemHistory]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                     (int64_t)(3 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
                           NSInteger count = [[UIApplication sharedApplication] applicationIconBadgeNumber];
                           if (count > 0) {
                               [itemHistory setBadgeValue:nil];
                               [[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
                           }
                       });
    }
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
