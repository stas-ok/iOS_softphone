//
//  AlertViewPresenter.h
//  softphone
//
//  Created by Anton Shavarin on 03/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface AlertViewPresenter : NSObject

+ (AlertViewPresenter*) sharedPresenter;

- (void) showAlertWithTitle: (NSString*) title Message: (NSString*) message ViewController: (UIViewController*) vc;

@end
