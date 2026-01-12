//
//  AlertViewPresenter.m
//  softphone
//
//  Created by Anton Shavarin on 03/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AlertViewPresenter.h"

@implementation AlertViewPresenter

+ (AlertViewPresenter*) sharedPresenter {
    static AlertViewPresenter *sharedPresenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedPresenter = [[AlertViewPresenter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedPresenter;
}

- (void) showAlertWithTitle: (NSString*) title Message: (NSString*) message ViewController: (UIViewController*) vc {
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:title
                                          message:message
                                          preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *action = [UIAlertAction
                             actionWithTitle:@"OK"
                             style:UIAlertActionStyleDefault
                             handler:^(UIAlertAction *action){
                                 DDLogDebug(@"ActionPhone action -> %@", action);
                             }];
    [alertController addAction:action];
    
    [vc presentViewController:alertController animated:YES completion:nil];
}

@end
