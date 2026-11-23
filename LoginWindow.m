/* 
   LoginWindow.h

   Class to allow the display of a borderless window.  It also
   provides the necessary functionality for some of the other nice
   things we want the window to do.

   Copyright (C) 2000 Gregory John Casamento 

   Author:  Gregory John Casamento <greg_casamento@yahoo.com>
   Date: 2000
   
   This file is part of GNUstep.

   This program is free software; you can redistribute it and/or
   modify it under the terms of the GNU General Public
   License as published by the Free Software Foundation; either
   version 2 of the License, or (at your option) any later version.
   
   This library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Library General Public License for more details.

   You should have received a copy of the GNU Library General Public
   License along with this library; see the file COPYING.LIB.
   If not, write to the Free Software Foundation,
   31 Milk Street #960789 Boston, MA 02196 USA.

   You can reach me at:
   Gregory Casamento, 14218 Oxford Drive, Laurel, MD 20707, 
   USA
*/

#import "LoginWindow.h"

#ifdef GNUSTEP
#import "unistd.h"
#else
#import "libc.h"
#endif

#define SHRINKFACTOR 70

@implementation LoginWindow

- (id)initWithContentRect:(NSRect)contentRect
		styleMask:(NSUInteger)styleMask
		  backing:(NSBackingStoreType)bufferingType
		    defer:(BOOL)flag
{
  id lw;
  
  // It was neccesary to override this method to get the borderless
  // window since it is not available from InterfaceBuilder.
  NSLog(@"LoginWindow class has been instantiated...");
  lw = [super initWithContentRect: contentRect
		styleMask: NSBorderlessWindowMask
		backing: bufferingType
		defer: flag];
  savedWindowRect = [self frame];
  return lw;
}

- (void)waggle
{
  NSPoint origin, savedOrigin;
  NSRect windowRect;
  int i = 0, j = 0;
  const NSTimeInterval stepDuration = 0.025;
    

  NSLog(@"Waggling window... %@",self);
  windowRect = [self frame];
  savedOrigin = windowRect.origin;
  origin = savedOrigin;

  for( j = 0; j < 4; j++ )
    {
      for( i = 0; i < 2; i++ )
        {
	  origin.x += 30;
	  [self setFrameOrigin: origin];
          [NSThread sleepForTimeInterval: stepDuration];
        }

      for( i = 0; i < 4; i++ )
        {
	  origin.x -= 30;
	  [self setFrameOrigin: origin];
          [NSThread sleepForTimeInterval: stepDuration];
        }

      for( i = 0; i < 2; i++ )
        {
	  origin.x += 30;
	  [self setFrameOrigin: origin];
          [NSThread sleepForTimeInterval: stepDuration];
        }
    }
  [self setFrameOrigin: savedOrigin];
  // [self close];
}

- (void)shrink
{
  savedWindowRect = [self frame];
  [self orderOut: self];
}

- (void)restore
{
  [self setFrame: savedWindowRect display: YES];
}

- (BOOL)canBecomeKeyWindow
{
  return YES;
}

- (BOOL)canBecomeMainWindow
{
  return YES;
}

- (void)displayPanel
{
  NSData *imageData = nil;
  NSString *imagePath = nil;
  NSImage *image = nil;
  NSRect windowRect;

  // Initialize the login image (TDB: This will change later when login images become
  // configurable.)
  imagePath = [[NSBundle mainBundle] pathForResource: @"loginPanel" ofType: @"tiff"];
  imageData = [NSData dataWithContentsOfFile: imagePath];
  image = [[NSImage alloc] initWithData: imageData];

  windowRect = [self frame];
  windowRect.size = [image size];
  savedWindowRect = windowRect;
  [self setFrame: windowRect display: NO];
  [loginImageView setImage: image];
  RELEASE(image);
  [loginImageView setNeedsDisplay: YES];
  [loginImageView setEditable: NO];
}

- (void)displayPowerButton
{
  NSData *imageData = nil, *altImageData = nil;
  NSString *imagePath = nil, *altImagePath = nil;
  NSImage *image = nil, *altImage = nil;

  // Initialize the power button image (TDB: This will change later 
  // when login images become configurable.)
  imagePath = [[NSBundle mainBundle] pathForResource: @"power" 
				     ofType: @"tiff"];
  altImagePath = [[NSBundle mainBundle] pathForResource: @"power_invert" 
					ofType: @"tiff"];
  imageData = [NSData dataWithContentsOfFile: imagePath];
  altImageData = [NSData dataWithContentsOfFile: altImagePath]; 
  image = [[NSImage alloc] initWithData: imageData];
  altImage = [[NSImage alloc] initWithData: altImageData];
  [powerButton setImage: image];
  [powerButton setAlternateImage: altImage];
  RELEASE(image);
  RELEASE(altImage);
  [powerButton setNeedsDisplay: YES];
}

- (void)displayRestartButton
{
  NSData *imageData = nil, *altImageData = nil;
  NSString *imagePath = nil, *altImagePath = nil;
  NSImage *image = nil, *altImage = nil;

  // Initialize the restart button image (TDB: This will change later 
  // when login images become configurable.)
  imagePath = [[NSBundle mainBundle] pathForResource: @"restart" 
				     ofType: @"tiff"];
  altImagePath = [[NSBundle mainBundle] pathForResource: @"restart_invert" 
					ofType: @"tiff"];
  imageData = [NSData dataWithContentsOfFile: imagePath];
  altImageData = [NSData dataWithContentsOfFile: altImagePath]; 
  image = [[NSImage alloc] initWithData: imageData];
  altImage = [[NSImage alloc] initWithData: altImageData];
  [restartButton setImage: image];
  [restartButton setAlternateImage: altImage];
  RELEASE(image);
  RELEASE(altImage);
  [restartButton setNeedsDisplay: YES];
}

- (void)displayHostname
{
  char hostname[256];
  char *dot;

  if (gethostname(hostname, sizeof(hostname)) != 0)
    strcpy(hostname, "localhost");
  hostname[sizeof(hostname) - 1] = '\0';
  dot = strchr(hostname, '.');
  if (dot != NULL)
    *dot = '\0';
  [hostnameText setBordered: NO];
  [hostnameText setBezeled: NO];
  [hostnameText setStringValue: [NSString stringWithUTF8String: hostname]];
}

- (void)initializeInterface
{
#ifdef DEBUG
  NSLog(@"Initialize interface window=%@",self);
#endif
  // Set up all elements of the display...
  [self displayPanel];
  [self displayPowerButton];
  [self displayRestartButton];
  [self displayHostname];
  [self center];
  savedWindowRect = [self frame];
}

@end





