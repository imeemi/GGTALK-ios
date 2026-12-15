//
//  CameraConnectorDelegate.h
//  ESStreamFramework
//
//  Created by Ping Zhang on 6/3/16.
//  Copyright © 2016 Oray. All rights reserved.
//
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIKit.h>
@protocol CameraConnectorDelegate <NSObject>

@optional
-(void)ownerVideoSizeChanged:(CGSize)size;
-(void)connectorPlayingImage:(CIImage *)img;
-(void)ownerCameraIndexChanged:(int)index;
@end
