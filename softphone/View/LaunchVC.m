//
//  LaunchVC.m
//
//  Created by Stas Okunskiy on 25.09.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import "LaunchVC.h"
#import "StyleApp.h"
#import "AppDelegate.h"
#import "Show.h"

static BOOL isRoot = false;

@interface LaunchVC (){
    NSString *account;
    NSString *password;
    NSString *domain ;
}


@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *activity;
@property (nonatomic)BOOL isGranded;
@end

@implementation LaunchVC

- (void) viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
        
    [StyleApp intents];
   
    self.accountLabel.text = @"";
    self.message.text = @"";
    self.activity.hidden = false;
    [self.activity startAnimating];
    
}

- (void) runApp:(NSNotification *)notif {
    DDLogDebug(@"\n\n runApp : %@ \n\n",notif);
     if (!isRoot){
         isRoot = true;
         [[Show share] showRootController];
     }
    //[[Show share] performSelector:@selector(showRootController) withObject:self afterDelay:1];

}


- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];

    self.isGranded = [[NSUserDefaults standardUserDefaults] boolForKey:@"ContactGranted"];
    BOOL hasCredentials = [self checkAccount];

    self.message.text = NSLocalizedString(@"Registering", @"Registration");
    if (self.isGranded && hasCredentials) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(runApp:)
                                                     name:kUpdateContact
                                                   object:nil];
        

        [[NSNotificationCenter defaultCenter] postNotificationName:kUpdateContact object:nil];
#if 0
        if (![AppDelegate shared].voip.isCall){
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                         (int64_t)(10 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                if (!isRoot){
                    isRoot = true;
                    [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
                    [[Show share] showRootController];

                }
            });
        }else{
            [[Show share] showRootController];
        }
#endif
        
        // goToLoginView
    }else{
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
//                                     (int64_t)(1.5f * NSEC_PER_SEC)),
//                       dispatch_get_main_queue(), ^{
        self.accountLabel.text = account; //self->account;
                           self.message.text = NSLocalizedString(@"Registering", @"Registration");
                           //self.activity.hidden = true;
                            [Show.share showRootController];
                           
    //                   });
    }
}

- (void) viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (BOOL) checkAccount{
    
    account = [SettingsManager.sharedSettingsManager AccountSipLogin];
    password = [SettingsManager.sharedSettingsManager AccountSipPassword];
    domain = [SettingsManager.sharedSettingsManager AccountSipDomain];
    self.accountLabel.text = account;
    DDLogDebug(@"\n\n account-> %@ | pass -> %@ | domain-> %@ \n\n ",account, password, domain);
    if( account.length && domain.length && password.length)
        return YES;
    else
        return NO;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/**
 [Voip.instans start];
 
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
 (int64_t)(1.5 * NSEC_PER_SEC)),
 dispatch_get_main_queue(), ^{
 [Voip.instans stop];
 });
 
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
 (int64_t)(5 * NSEC_PER_SEC)),
 dispatch_get_main_queue(), ^{
 [Voip.instans start];
 });
 **/

/*
 #pragma mark - Navigation
 
 // In a storyboard-based application, you will often want to do a little preparation before navigation
 - (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
 // Get the new view controller using [segue destinationViewController].
 // Pass the selected object to the new view controller.
 }
 */

@end
