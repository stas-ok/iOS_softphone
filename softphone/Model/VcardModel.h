//
//  VcardModel.h
//  softphone
//
//  Created by Anton Shavarin on 17/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NumberTypeModel.h"

@interface VcardModel : NSObject

@property (nonatomic, retain) NSString* kind;
@property (nonatomic, retain) NSString* fullName;
@property (nonatomic, retain) NSString* uid;
@property (nonatomic, retain) NSString* categories;
@property (strong, nonatomic) NSMutableArray<NumberTypeModel*>* telNumbers;
@property (nonatomic, retain) NSString* imppUri;
@property (nonatomic, retain) NSString* email;
@property (strong, nonatomic) NSMutableArray<NSString*>* participants;

@end
