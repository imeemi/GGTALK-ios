//
//  HandingException.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 14-1-6.
//  Copyright (c) 2014年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface HandingException : NSException
- (id)initWithName:(NSString *)aName reason:(NSString *)aReason userInfo:(NSDictionary *)aUserInfo;
@end
