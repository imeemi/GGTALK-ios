//
//  DesktopConnectorDelegate.h
//  OMCSFramework
//
//  Created by Ping Zhang on 26/07/2017.
//  Copyright © 2017 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol DesktopConnectorDelegate<NSObject>
@optional
-(void)ownerDesktopSizeChanged:(CGSize)size;
-(void)ownerOutputChanged;
-(void)ownerAllowControlChanged;
@end
