//
//  BaseOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 7/6/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "RapidPassiveEngine.h"

@interface BaseOutter : NSObject
{
@protected
   RapidPassiveEngine *_engine;
}

- (id)initWithRapidPassiveEngine:(RapidPassiveEngine *)engine;
- (id)init __attribute__((unavailable("Not support")));

@end
