import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Math;

// Alias Graphics to Gfx to ensure no symbol conflicts
using Toybox.Graphics as Gfx;

class jlcView extends WatchUi.WatchFace {

    var hourHand, minHand, secHand;

    // 1. PIVOT POINTS (Your measurements)
    var hourCenter as Array<Number> = [19, 134]; 
    var minCenter  as Array<Number> = [15, 210]; 
    var secCenter  as Array<Number> = [20, 330];

    // 2. IMAGE DIMENSIONS (Your manual inputs)
    var hourSize as Array<Number> = [37, 175]; 
    var minSize  as Array<Number> = [30, 250];
    var secSize  as Array<Number> = [40, 660];

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));

        System.println("DEBUG: Creating Buffers...");
        
        // Use the new helper that supports Fenix 8 Memory Pool
        hourHand = createHandBuffer(Rez.Drawables.HandHour, hourSize[0], hourSize[1]);
        minHand  = createHandBuffer(Rez.Drawables.HandMin,  minSize[0],  minSize[1]);
        secHand  = createHandBuffer(Rez.Drawables.HandSec,  secSize[0],  secSize[1]);
        
        System.println("DEBUG: Buffers Created.");
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc); // Draw Background

        if (hourHand == null || minHand == null || secHand == null) {
            return;
        }

        var clockTime = System.getClockTime();
        
        // Calculate Angles
        var h_angle = ((clockTime.hour % 12) + clockTime.min / 60.0) / 12.0 * Math.PI * 2;
        var m_angle = clockTime.min / 60.0 * Math.PI * 2;
        var s_angle = clockTime.sec / 60.0 * Math.PI * 2;

        // Draw Hands
        drawRotatedHand(dc, hourHand, h_angle, hourCenter[0], hourCenter[1]);
        drawRotatedHand(dc, minHand,  m_angle, minCenter[0],  minCenter[1]);
        drawRotatedHand(dc, secHand,  s_angle, secCenter[0],  secCenter[1]);
    }

    // Helper: Uses createBufferedBitmap (Required for Fenix 8 / API 4+)
    function createHandBuffer(rezId, w, h) {
        var options = {
            :width => w,
            :height => h
            // No palette = True Color
        };
        
        // FIX: Use Gfx.createBufferedBitmap instead of new Gfx.BufferedBitmap
        // This allocates in the Graphics Pool (High RAM) and is required on newer devices.
        var result = Gfx.createBufferedBitmap(options);
        var bb = null;

        // Handle the result (It might be a Reference or a direct Bitmap)
        if (result has :get) {
            bb = result.get(); // It's a BufferedBitmapReference
        } else {
            bb = result; // It's a BufferedBitmap (older devices)
        }

        if (bb == null) {
            System.println("ERROR: Failed to create buffer for " + rezId);
            return null;
        }
        
        // Load and Draw the image
        var loadedRes = WatchUi.loadResource(rezId);
        var targetDc = bb.getDc();
        targetDc.drawBitmap(0, 0, loadedRes);

        return bb;
    }

    function drawRotatedHand(dc, image, angle, rotX, rotY) {
        var screenCenterW = dc.getWidth() / 2;
        var screenCenterH = dc.getHeight() / 2;

        var transform = new Gfx.AffineTransform();
        
        transform.translate(screenCenterW, screenCenterH);
        transform.rotate(angle);
        transform.translate(-rotX, -rotY);

        dc.drawBitmap2(0, 0, image, {
            :transform => transform,
            :filterMode => Gfx.FILTER_MODE_BILINEAR 
        });
    }

    function onHide() as Void { }
    function onExitSleep() as Void { }
    function onEnterSleep() as Void { }
}