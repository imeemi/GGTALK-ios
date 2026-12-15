//
//  ChatGroupDelegate.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/3/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//


#import "ChatUnit.h"
@protocol ChatGroupDelegate <NSObject>
@optional
-(void)someoneExit:(ChatUnit *)userChatUnit;
-(void)someoneJoin:(ChatUnit *)userChatUnit;
@end
