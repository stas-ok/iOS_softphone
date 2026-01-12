
//  Created by Stas Okunskiy on 06.01.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//
#import "AppDelegate.h"

#ifndef Logger_h
#define Logger_h

//#import "CocoaLumberjack.h"
#import <CocoaLumberjack/CocoaLumberjack.h>

#undef LOG_LEVEL_DEF
#define LOG_LEVEL_DEF ddLogLevel
#ifdef DEBUG
__unused static const int ddLogLevel =  DDLogFlagDebug;

#else
// EnableLog
//////////////////////////////////////
// Change this for release version //
////////////////////////////////////
//__unused static const int myLibLogLevel =  DDLogFlagDebug;
__unused static const int ddLogLevel = DDLogFlagDebug;

#endif

#endif /* Logger_h */
