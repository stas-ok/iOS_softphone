//
//  softphoneTests.m
//  softphoneTests
//
//  Created by Anton Shavarin on 27/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <XCTest/XCTest.h>
#import "../softphone/Util/Adapter/XmlParser.h"
#import "../softphone/Manager/DBManager.h"

@interface softphoneTests : XCTestCase

@end

@implementation softphoneTests

- (void)setUp {
    [super setUp];
    // Put setup code here. This method is called before the invocation of each test method in the class.
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    [super tearDown];
}

- (void)testExample {
    // This is an example of a functional test case.
    // Use XCTAssert and related functions to verify your tests produce the correct results.
}

- (void) testAddCallHistoryDictionary {
    // test call
    //    CallDictionaryCallID = 0;
    //    CallDictionaryCallerRemoteURI = "79169726166@sAPI04.14.rt.ru";
    //    CallDictionaryDialogState = SipCallStateIncoming;
    //    CallDictionaryDirection = incoming;
    //    CallDictionaryHasVideo = 0;
    //    CallDictionaryLocalURI = "sve@sAPI04.14.rt.ru";
    //    CallDictionaryRemoteURI = "<sip:79169726166@sAPI04.14.rt.ru>";
    //    CallDictionaryScheme = tel;
    //    CallDictionaryState = 2;
    //    CallDictionaryUUID = "DA87A676-E941-4788-AF3E-8E595531F975";
    //    CallerName = "";
    //    CallerNumber = 79169726166;
    //    DidHangUp = 0;
    //    HasStreamVideo = 0;
    //    Hold = 0;
    //    Mic = 0;
    //    Speaker = 0;
    
     NSMutableDictionary *callDic = [[NSMutableDictionary alloc] init];
    [callDic setValue:[NSNumber numberWithInt: 0] forKey:@"CallDictionaryCallID"];
    [callDic setValue:@"79169726166@sAPI04.14.rt.ru" forKey:@"CallDictionaryCallerRemoteURI"];
    [callDic setValue:@"SipCallStateIncoming" forKey:@"CallDictionaryDialogState"];
    [callDic setValue:@"incoming" forKey:@"CallDictionaryDirection"];
    [callDic setValue:[NSNumber numberWithInt: 0] forKey:@"CallDictionaryHasVideo"];
    [callDic setValue:@"sve@sAPI04.14.rt.ru" forKey:@"CallDictionaryLocalURI"];
    [callDic setValue:@"<sip:79169726166@sAPI04.14.rt.ru>" forKey:@"CallDictionaryRemoteURI"];
    [callDic setValue:@"tel" forKey:@"CallDictionaryScheme"];
    [callDic setValue:[NSNumber numberWithInt: 2] forKey:@"CallDictionaryState"];
    [callDic setValue:@"DA87A676-E941-4788-AF3E-8E595531F975" forKey:@"CallDictionaryUUID"];
    [callDic setValue:@"" forKey:@"CallerName"];
    [callDic setValue:@"79169726166" forKey:@"CallerNumber"];
    [callDic setValue:[NSNumber numberWithInt:0] forKey:@"DidHangUp"];
    [callDic setValue:[NSNumber numberWithInt:0] forKey:@"HasStreamVideo"];
    [callDic setValue:[NSNumber numberWithInt:0] forKey:@"Hold"];
    [callDic setValue:[NSNumber numberWithInt:0] forKey:@"Mic"];
    [callDic setValue:[NSNumber numberWithInt:0] forKey:@"Speaker"];
    
    [[DBManager sharedManager] addCallHistoryDictionary:dictionary];
    
    NSAssert(true, @"Add asset here later");
}

- (void) testGetContacts {
    
    NSString* location = @"/pathToSampleFile.txt";
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    
    if ([fileManager fileExistsAtPath:location]){
        NSString *content = [NSString stringWithContentsOfFile:location encoding:NSUTF8StringEncoding error:nil];
        
        XmlParser* xmlParser = [[XmlParser alloc] init];
        
        NSMutableArray<VcardModel*>* vcards = [xmlParser parseXMLWithData:[content dataUsingEncoding:NSUTF8StringEncoding allowLossyConversion:NO]];
        
        if (vcards == nil) {
            XCTFail(@"VCards collection is nil");
        }
        else if (vcards.count == 0) {
            XCTFail(@"VCards collection is empty");
        }
        else {
            // This is the correct result
            XCTAssert(true);
        }
    }
    else {
        XCTFail(@"XML file does not exists at target location");
    }
}
    
    - (void)testPerformanceExample {
        // This is an example of a performance test case.
        [self measureBlock:^{
            // Put the code you want to measure the time of here.
        }];
    }

@end
