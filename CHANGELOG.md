Sponsored by [MyText.ai](https://mytext.ai)

[![](./example/SponsoredByMyTextAi.jpg)](https://mytext.ai)

## 13.3.4

* Fix: `DetectScroll` now only reacts to its closest scrollable descendant, as documented.
  Before, scrollables nested inside it (for example, a horizontal list inside a vertical
  list) would also change `canScroll` and call `onChange`. For example, when the nested
  list stopped overflowing, `canScroll` became false, although the outer list could still
  scroll. To detect a nested scrollable, wrap it with its own `DetectScroll`.

## 13.3.2

* `WrapSuper` now supports right-to-left text
  ([#16](https://github.com/marcglasberg/assorted_layout_widgets/issues/16)). The new
  `textDirection` parameter defaults to the ambient `Directionality`. In right-to-left
  text, the children of each line are placed from right to left. The line breaks don't
  change.

* New `WrapSuperAlignment.start` and `WrapSuperAlignment.end` alignments, which follow the
  text direction. `start` is now the default alignment of `WrapSuper` and
  `ButtonBarSuper`, instead of `left`. The existing `left`, `right` and `center` alignments
  are unchanged, and ignore the text direction.

* **Behavior change:** Inside a right-to-left `Directionality`, a `WrapSuper` or
  `ButtonBarSuper` now places its children from right to left. If you don't set
  `alignment`, its lines are now aligned to the right. To keep the previous layout, use
  `textDirection: TextDirection.ltr` and `alignment: WrapSuperAlignment.left`.

* New `WrapSuper.crossAxisAlignment` parameter
  ([#28](https://github.com/marcglasberg/assorted_layout_widgets/issues/28)). It aligns
  children shorter than the tallest child in their line to the top (`start`, the default),
  center or bottom (`end`) of the line, just like in a `Wrap`.

* Fix: The dry layout and intrinsic height of a `WrapSuper` now match its actual layout.
  Before, they always used the `WrapType.fit` line breaks and the children's own widths,
  so they were wrong for `WrapType.balanced` (the default) and for `WrapFit.divided`,
  `proportional` and `larger`. They also reported the width of the widest line, while
  `WrapSuper` actually takes all the available width. This affected widgets that measure
  their children, such as `IntrinsicHeight`.

* Fix: The max intrinsic width of a `WrapSuper` now includes the `spacing` between its
  children. Before, a `WrapSuper` given its max intrinsic width (for example, inside an
  `IntrinsicWidth`) would wrap its last child to a second line.

* Fix: A `WrapSuper` with an unbounded width (for example, inside an `UnconstrainedBox`)
  now places all its children in a single line, and is as wide as that line. Before, it
  threw an error.

* `ScrollShadow` now supports horizontal scrollables. They show shadows at the left and
  right edges, configured by the new `left*` and `right*` parameters (visibility, color,
  divider color, paddings and radius). The existing `top*` and `bottom*` parameters and
  defaults are unchanged, and still apply to vertical scrollables. Shadows are placed on
  the physical edges, taking `reverse` and the text direction (RTL) into account.

* **Behavior change:** A `ScrollShadow` around a horizontal scrollable now shows left and
  right shadows (by default, `ShadowVisibility.whenScrolled`), and no longer shows top
  and bottom shadows for it. This also applies to a `PageView` or `TabBarView`: the
  shadows now follow the pages (left and right), and the vertical lists inside the pages
  no longer drive the top and bottom shadows. To keep top and bottom shadows for those
  lists, wrap each one with its own `ScrollShadow`. To turn off the new left and right
  shadows, use `leftShadowVisibility: ShadowVisibility.alwaysOff` and
  `rightShadowVisibility: ShadowVisibility.alwaysOff`.

* Fix: `ScrollShadow` now only reacts to its closest scrollable descendants. Before,
  scrollables nested inside them (for example, a horizontal list inside a vertical list,
  or the inner list of a `NestedScrollView`) would also drive its shadows. To show
  shadows for a nested scrollable, wrap it with its own `ScrollShadow`.

* Fix: When the scrollable changes axis (for example, the child is rebuilt from a
  vertical list to a horizontal one), the shadows of the previous axis are now cleared.
  When the scrollable is removed (for example, the child is replaced by a widget that
  doesn't scroll), its shadows are now cleared too.

* A vertical and a horizontal scrollable can now drive the shadows at the same time, for
  example the two axes of a `TwoDimensionalScrollView` (like a `TableView`), or a
  vertical and a horizontal list side by side.

* Fix: Changing the parameters of a `ScrollShadow` (visibility, colors, paddings, radius,
  elevation and `ifHidesShadowForNegativeScroll`) after it was first built is now
  applied immediately. Before, the new values were ignored.

* Performance improvements: `RowSuper`, `ScrollShadow`, `Button`, `CircleButton`,
  `ColumnSuper`.

* Small fixes in `ColumnSuper`, `RowSuper`, `FitHorizontally`, `Box`.

* Fix: `AnimatedBetween.showHide` no longer prints debug information by default (its
  `printDebug` parameter now defaults to false, as documented).

* Fix: A `SideBySide` with more than two children can now have a `GlobalKey`.

## 13.1.0

* New `AnimatedBetween.onEnd` callback.

* `SideBySide` now supports `CrossAxisAlignment.stretch` and `CrossAxisAlignment.baseline`
  (which requires the new `textBaseline` parameter, just like in a `Row`). Before, they
  threw an `UnimplementedError`. When the available height is unbounded (for example,
  inside a `Column`), `stretch` stretches all children to the height of the tallest one.

## 13.0.0

* **Breaking:** Migrate to the standalone `material_ui` and `cupertino_ui` packages.
  Requires Flutter 3.44 / Dart 3.12 or newer. Applications using this package's
  Material or Cupertino widgets should migrate their corresponding imports too,
  so that themes, routes, and public UI types come from the same libraries.

* **Breaking:** Removed deprecated code:
    * `TextOneLine` widget: Use `Text` with `maxLines: 1`, instead.
    * `SideBySide.startChild` and `SideBySide.endChild`: Use the `children` property
      instead.
    * `SideBySide.innerDistance`: Use the `gaps` property instead.
    * `KeyboardDismiss` widget: Use the `Keyboard` widget instead. Recommended:
      `Keyboard(iOsCloseOnTap: true, iOsCloseOnSwipe: true, iOsRemoveFocusOnTap: true, child: ...)`.
    * `KeyboardDismiss.keyboardDismiss()`: Use `Keyboard.close()` instead.
    * `isScrolled` (of `DetectScroll`): Use `canScroll` instead.

* **Breaking:** `ButtonBarSuper` is now a replacement for `OverflowBar` (which replaced
  the deprecated `ButtonBar`), instead of for `ButtonBar`:
    * `lineSpacing`: Renamed to `overflowSpacing`, as in `OverflowBar`.
    * `buttonTextTheme`, `buttonMinWidth`, `buttonHeight`, `buttonPadding` and
      `layoutBehavior`: Removed, as `OverflowBar` doesn't have them. Style the buttons
      themselves instead (for example, with `ElevatedButton.styleFrom`).
    * It no longer adds padding around the buttons, and no longer reads the deprecated
      `ButtonBarTheme`. Use `spacing`, `overflowSpacing` and a `Padding` widget instead.
    * New `key` parameter.

## 12.16.0

* New `Keyboard.isOpening(context)` and `Keyboard.isClosing(context)`, to check whether
  the keyboard is currently moving up or down.

* New `Keyboard.openFraction(context)`, which returns how much the keyboard is open, from
  `0` (closed) to `1` (fully open). Widgets that call it rebuild on every frame while the
  keyboard moves, so you can animate them together with the keyboard.

* New `KeyboardSwitch` parameters `opening` and `closing`, shown while the keyboard is
  moving up or down.

* New `KeyboardSwitch.fractionBuilder` constructor, whose callback receives how much the
  keyboard is open, and whether it's currently opening or closing.

* New `Keyboard` params `percentIsOpen` and `percentIsClosed` (both default `0`),
  from `0` to `1`, as a fraction of the height of the fully open keyboard. The
  `percentIsOpen` controls when `Keyboard.isOpen` becomes true while the keyboard is
  opening, and the `percentIsClosed` controls when `Keyboard.isClosed` becomes true while
  it's closing. For example, `percentIsOpen: 1` considers the keyboard open only when
  it's fully open, and `percentIsClosed: 1` considers it closed as soon as it starts
  closing. The defaults keep the previous behavior: open as soon as it starts opening,
  and closed only when it closes completely.

## 12.15.5

* New `AnimatedSymbol` widget, which draws a plus, minus, times, check, equals or colon
  symbol, and animates smoothly between them when the symbol changes. You can choose the
  thickness of the lines, the color, and the size of the widget.

  ![](https://raw.githubusercontent.com/marcglasberg/assorted_layout_widgets/refs/heads/master/example/lib/images/symbols.gif)

## 12.14.0

* New `NoSpacesTextInputFormatter.trim()` constructor. While the default
  `NoSpacesTextInputFormatter()` removes all whitespace, the `trim` one allows
  whitespace but keeps it tidy while the user types: whitespace can never be the
  first character of the text; line breaks are allowed, but at most one completely
  blank line in a row; spaces and tabs are removed from the end of every line,
  except from the last line (the one currently being typed); and double spaces are
  not allowed (a run of spaces/tabs is reduced to a single space).

## 12.13.2

* New `RowProportional` parameter `reservedPadding` (default `null`): the fixed
  horizontal padding (left plus right) that each child has inside of it. Providing it
  (even with a value of zero) completely changes the way the available space is
  divided between the children: the row then treats that padding as a fixed part of
  each child, that never scales. If the available space is exactly the total of the
  preferred widths of the children, they get exactly their preferred widths; if there
  is more space, the extra space is divided **equally** between the children (and not
  proportionally); and if there is less space, the paddings are kept and only the rest
  of the children shrink, proportionally.

  For example, two children with preferred widths of 60 and 100 (two texts of 30 and
  70 pixels, each one with a horizontal padding of 15 pixels) with
  `reservedPadding: 30`, get 60 and 100 pixels when the available space is 160; 480
  and 520 pixels when it's 1000 (the 840 extra pixels are divided equally); and 42 and
  58 pixels when it's 100 (60 pixels are kept for the paddings, and the other 40 are
  divided between the texts, proportionally to 30 and 70).

  When you don't provide the `reservedPadding` (the default), all the available space
  is simply divided proportionally to the preferred widths, exactly as before.

## 12.12.1

* The new `SquircleBorder` class is similar to Flutter's `ContinuousRectangleBorder`,
  but it allows more configuration options. It defines a rounded-rectangle shape (like a
  "squircle") where two things are chosen independently: how big the corners are,
  and how the corner curve looks.

  ![](https://raw.githubusercontent.com/marcglasberg/assorted_layout_widgets/refs/heads/master/example/lib/images/squircle_border1.png)
  ![](https://raw.githubusercontent.com/marcglasberg/assorted_layout_widgets/refs/heads/master/example/lib/images/squircle_border2.png)

## 12.11.0

* New `Keyboard` parameter `closeOnTapOnlyIfKeyboardIsOpen` (default `true`). When
  `true`, the close-on-tap behavior (`iOsCloseOnTap` / `androidCloseOnTap`) acts only
  when the **system** keyboard is actually open: while it's closed, tapping an empty area
  of the screen does nothing.

## 12.10.0

* New `TimeBuilder.each` constructor, which rebuilds once for each given `interval` of
  time: `TimeBuilder.each(interval: const Duration(seconds: 5), builder: ...)` rebuilds
  each 5 seconds. The ticks are aligned to the clock and never drift, so a 5 second
  interval ticks when the clock reaches the seconds 0, 5, 10, 15 etc. The optional
  `numberOfTicks` parameter stops the rebuilds after that number of ticks.

## 12.8.0

* New `RowProportional` widget, which arranges its children horizontally,
  dividing all the available horizontal space between them, proportionally to
  their preferred (natural, intrinsic) widths. Children are forced to their
  calculated widths, so the row never overflows: with extra space the children
  grow, and with less space they shrink, always keeping their relative
  proportions. Wrapping a child in an `Expanded` multiplies its preferred width
  by the `flex`, while a `Flexible` also allows the child to be smaller than its
  calculated width. If one or more children are `Spacer`s, there is no scaling
  anymore: the other children get their preferred widths, and the leftover space
  is divided between the spacers.

  ![](https://raw.githubusercontent.com/marcglasberg/assorted_layout_widgets/refs/heads/master/example/lib/images/RowProportional.gif)

* New `FixedWidth` widget, to be used as a direct child of `RowProportional`,
  gives a child an immutable width that never scales and does not participate in
  the proportional distribution of space. Use `FixedWidth(width: 8)` with no
  child for a fixed 8 pixel gap, `FixedWidth(width: 50, child: ...)` to pin a
  child at exactly 50 pixels, or `FixedWidth(child: ...)` with no width to fix a
  child at its own preferred width. If the fixed widths alone exceed the
  available space, they shrink proportionally to each other, so the row still
  never overflows.

## 12.7.1

* `AnimatedBetween` now reports proper intrinsic dimensions, so it can be used
  inside parents that measure children by intrinsics (`IntrinsicWidth`,
  `IntrinsicHeight`, `RowSuper`, etc.). At rest it reports its child's
  intrinsics; mid-transition it reports the current animated box size, so
  intrinsic-measuring parents animate along. Visual behavior is unchanged.

## 12.7.0

* `ThousandsSeparatorTextInputFormatter` now accepts an `allowedIntegerDigits`
  parameter that limits the integer part to the given number of digits, just
  like `allowedDecimals` limits the fractional part. Leading zeros don't count
  toward the limit, since they are stripped anyway.

## 12.6.2

* New `OtpCodeVerificationField` widget for one-time-password / verification
  flows: a row of digit boxes that auto-submits when the last character is
  entered, with built-in handling for wrong-code, verification-failure, and
  expiry states, plus an optional countdown timer. Accepted characters are
  configurable via `codeType`, `codeLetterSet`, `codeLetterCasing`, and
  `customSet`, and almost everything visual can be customized.

  ![](https://raw.githubusercontent.com/marcglasberg/assorted_layout_widgets/refs/heads/master/example/lib/images/otp_video.gif)

* New `Email` class for email-address handling: `isValid()` validates an
  address (with optional top-level-domain and international-character support),
  `sanitize()` strips obviously invalid characters, and `tryFix()` attempts to
  repair an invalid address into a valid one. The matching
  `EmailTextInputFormatter` uses `sanitize()` to strip invalid characters as
  the user types.

* New `CapitalizationTextInputFormatter` capitalizes text as the user types,
  with options for uppercase, lowercase, first-letter, or English title case.

* New `NumbersTextInputFormatter` allows only numeric input — integer, or
  decimal with locale-aware, dot, or comma separators.

* New `AllowedCharsTextInputFormatter` allows only the characters that match a
  given regular expression, filtering out everything else.

* New `NoSpacesTextInputFormatter` prevents the user from typing any whitespace,
  removing spaces, tabs, and newlines from the input.

* New `AlwaysAtTheEndTextInputFormatter` forces the cursor to always stay at the
  end of the text being typed.

* New `StringDotLengthLimiterTextInputFormatter` limits text by Dart's
  `String.length` (instead of grapheme clusters), useful when matching server,
  database, or file-format limits.

## 12.5.1

* Widget `KeyboardDismiss` is now **deprecated**.

  To fix the deprecation warning, replace:

  ```
  KeyboardDismiss(child: ...)
  ``` 

  with:

  ```
  Keyboard(
    iOsCloseOnTap: true, 
    iOsCloseOnSwipe: true, 
    iOsRemoveFocusOnTap: true, 
    child: ...
  )
  ``` 

* The new `Keyboard` widget allows you to show different content depending on whether
  the system keyboard is open or closed. If also controls the behavior of the system
  keyboard on both iOS and Android, including auto-dismissing the keyboard when the user
  taps outside it or swipes down from just above the keyboard edge.

  Place the `Keyboard` widget near the top of the widget tree, where it has the same size
  as the screen, for example, in `MaterialApp.builder`, above any `Scaffold`. For example:

  ```
  MaterialApp(
    builder: (BuildContext context, Widget? child) => 
      Keyboard(     
        iOsCloseOnTap: true,
        iOsCloseOnSwipe: true,
        iOsRemoveFocusOnTap: true,
        child: ...,
      );
  ```                    

  Here are the constructor parameters:

    - `iOsCloseOnTap` closes the keyboard when the user taps an empty
      area of the screen, on the iOS.
    - `iOsCloseOnSwipe` closes the keyboard when the user swipes down
      from just above the keyboard edge, on the iOS.
    - `iOsRemoveFocusOnTap` controls whether focus is also removed from any focused
      element when the keyboard is dismissed by a tap, on the iOS.
    - `iOsRemoveFocusOnSwipe` controls whether focus is also removed from any focused
      element when the keyboard is dismissed by a swipe, on the iOS.
    - `androidCloseOnTap` closes the keyboard when the user taps an empty
      area of the screen, on the Android.
    - `androidCloseOnSwipe` closes the keyboard when the user swipes down
      from just above the keyboard edge, on the Android.
    - `androidRemoveFocusOnTap` controls whether focus is also removed from any focused
      element when the keyboard is dismissed by a tap, on the Android.
    - `androidRemoveFocusOnSwipe` controls whether focus is also removed from any focused
      element when the keyboard is dismissed by a swipe, on the Android.

  The default is `false` for all the above parameters.

  ## Recommendation

  On the iOS, it's common for the keyboard to auto-dismiss when the user taps outside it
  or swipes down from just above the keyboard edge. Usually, when the keyboard is
  dismissed by a tap, the focused element also loses focus, but when it's dismissed by
  a swipe, the focused element retains focus (and may re-open the keyboard if it's
  tapped).

  On the Android, the default is that the keyboard only closes when the user taps the back
  button or executes the back gesture.

  For these reasons, the recommended configuration is:

  ```
  Keyboard(
    iOsCloseOnTap: true,
    iOsCloseOnSwipe: true,
    iOsRemoveFocusOnTap: true,
    child: ...
  );
  ```   

* `Keyboard.isOpen(context)` can be used to check whether the keyboard is currently open
  or not. Example usage: `bool isKeyboardOpen = Keyboard.isOpen(context);`.

* Use `Keyboard.open()` and `Keyboard.close()` to programmatically open and close the
  system keyboard.

* The new `KeyboardSwitch` widget renders different content depending on whether
  the system keyboard is open or closed. There are two ways to use it:

    1) The default constructor takes optional `open` and `closed` widgets. The `open`
       widget is shown when the keyboard is open, and the `closed` widget when it is
       closed. Both are optional, and a missing slot renders nothing. Example usage:

       ```
       KeyboardSwitch(
          open: Text('Keyboard is open'),
          closed: Text('Keyboard is closed'),
       )
       ```

    2) The `KeyboardSwitch.builder` constructor takes a `builder` callback that receives
       the current `isOpen` state, so you can build any widget you want based on it.
       Example usage:

       ```
       KeyboardSwitch.builder(
          (context, isOpen) => Icon(isOpen ? Icons.keyboard : Icons.keyboard_hide),
       )
       ```

  Note `KeyboardSwitch` only works if you add a `Keyboard` widget ancestor.
  An error will be thrown if you try to use it without a `Keyboard` ancestor.

## 12.4.2

* Added `AnimatedBetween` widget, which animates smoothly between two children,
  cross-fading their content while resizing the enclosing box. The old and new
  children can differ in both width and height, and their sizes don't need to be
  known in advance. The convenience constructor `AnimatedBetween.showHide` animates
  a single widget in and out.

## 12.3.1

* Added `ThousandsSeparatorTextInputFormatter`, a formatter for your text-field that
  formats
  numeric input with thousands separators as the user types, while preserving the caret
  position. It accepts integers and decimals.

* Added `KeepTallest` widget, which tracks its child's height and never visually shrinks
  below the tallest height observed so far. Useful for preventing layout jumps when
  switching between children of different heights (e.g. tab content inside scrollables).
  Optionally supports animated shrinking back to the child's natural height, with
  configurable delay, duration, curve, and minimum shrink threshold.

## 12.0.0

* Bumped environment:
    - sdk: '>=3.9.2 <4.0.0'
    - flutter: ">=3.35.6"

* Fixed `Button` visual bug: When `delay` is true and the user taps quickly (before the
  delay timer fires), the visual press feedback now still shows briefly using
  `minVisualTapDuration`, instead of being skipped entirely.

## 11.0.0

* Breaking change: The signature of the builders of `TimeBuilder` have been changed.
  They all now use **named** parameters, and also get a new `initialTime` parameter that
  was not present before. Migration should be straightforward, Refer to the README for
  more information.

## 10.7.0

* The `ScrollShadow` widget adds a shadow at the top and/or bottom, to scrollables like
  `SingleChildScrollView` or `ListView` etc., when the content doesn't fit the
  scrollable's viewport. As the shadow appears only if there is content outside the
  viewable area, this gives the user an indication if there is more content to be seen
  or not.

## 10.6.1

* The `DetectScroll` widget can detect if the content of a Scrollable is larger than the
  Scrollable itself, which means that the content can be scrolled, and that a scrollbar
  is likely visible. It can also tell you the probable width of that scrollbar.

  This is useful for positioning widgets relative to the scrollbar, so that the
  scrollbar doesn't overlap them. This can be important when the scrollbar is
  permanently visible, usually on the Web and desktop.

  Note that `DetectScroll` will only detect the scrolling of its **closest** scrollable
  descendant (a scrollable is a `SingleChildScrollView`, `ListView`, `GridView` etc.).
  Usually, you'd wrap the scrollable you care about directly with a `DetectScroll`.
  For example:

  ```

DetectScroll (child: SingleChildScrollView (child: Column (...
...
);

  ```

  To get the current scroll state and the scrollbar width, descendants can call:

  ```

bool canScroll = DetectScroll.of (context).canScroll;
double scrollbarWidth = DetectScroll.of (context).scrollbarWidth;

  ```

  For example, suppose you want to add a help button to the top-right corner of a
  scrollable, and account for the scrollbar width only if it's visible:

  ```

bool canScroll = DetectScroll.of (context).canScroll;
double scrollbarWidth = DetectScroll.of (context).scrollbarWidth;

return Stack (children: [
child,
Positioned (right: canScroll ? scrollbarWidth : 0,
top: 0,
child: HelpButton (),
),
],
);

  ```

  Another alternative is using the optional `onChange` callback of the `DetectScroll`:

  ```

DetectScroll (onChange: ({
required bool canScroll,
required double scrollbarWidth,
}) {
// Do something.
}
child: ...
),

  ```     

## 10.5.0

* The `SideBySide` widget now has a `mainAxisSize` property the determines whether it
  will occupy the full available width (`MainAxisSize.max`) or only as much as it
  needs (`MainAxisSize.min`).

## 10.3.0

* `CircleButton` now accepts an optional custom builder function to modify the button's
  child widget. This can be used to animate the button when the button is tapped,
  or when the mouse is over it. For example:

  ```

CircleButton (icon: Icon (Icons.shopping_cart),     
builder: ({
required bool isHover,
required bool isPressed,
required Widget child,
}) =>
AnimatedScale (scale: isPressed ? 0.85 : 1.0,
duration: const Duration (milliseconds: 50),
child: child,
),
);

  ```  

  Try running
  the [example](https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_button_and_circle_button.dart).

## 10.2.4

* `SideBySide` widget now allows for any number of children, not just two. Example:

  ```

SideBySide (children: [
Text ("Hello!", textWidthBasis: TextWidthBasis.longestLine),
Text ("How are you?", textWidthBasis: TextWidthBasis.longestLine),
Text ("I'm good, thank you.", textWidthBasis: TextWidthBasis.longestLine),
],
gaps: [8.0, 12.0],
);

  ```

  The `SideBySide` widget achieves layouts that are not possible with `Row` or `RowSuper`
  widgets. Read the documentation for more information.

  **Deprecated usage:** The `startChild` and `endChild` parameters are deprecated.
  Use the `children` parameter instead. The `innerDistance` parameter is also deprecated.
  Use the `gaps` parameter instead.

  For example, this deprecated code:

  ```

return SideBySide (startChild: Text ("Hello!", textWidthBasis:
TextWidthBasis.longestLine),
endChild: Text ("How are you?", textWidthBasis: TextWidthBasis.longestLine),
innerDistance: 8.0,
);

  ```

  Should be replaced with:

  ```

return SideBySide (children: [
Text ("Hello!", textWidthBasis: TextWidthBasis.longestLine),
Text ("How are you?", textWidthBasis: TextWidthBasis.longestLine),
],
gaps: [8.0],
);

  ```

## 10.1.2

* The `Box` widget can now have a `decoration`, as well as a `decorationPosition`.
  Previously, if a `Container` had a decoration you could not replace it with a `Box`,
  but now you can. Note the `Box` is a little more flexible than the `Container` when you
  define a `color` and a `BoxDecoration` or a `ShapeDecoration` at the same time, as
  the `Box` will only throw an error if the `color` is defined twice.

* You can use `Box.gap()` to create a small gap between widgets:

  ```

Column (children: [
Text ('A'),
const Box.gap (8), // 8.0 pixel gap
Text ('B'),
]);

  ```

## 10.0.4

* Fixed `GestureDetector` ordering issue for `RowSuper` and `ColumnSuper` when
  the `invert` param is `true`.

## 10.0.3

* Removed `KeyboardDismiss` dependency on `dart:io` to make it compatible with platform
  web.

* Now `CircleButton` can specify `hoverColor` (default is no color),
  and `cursor` (the default is `SystemMouseCursors.click`, but you can pass `null` to
  set it as `MouseCursor.defer`).

## 9.0.2

* Added `Pad.addValues` and `Pad.subtractValues`.

## 9.0.1

* Flutter 3.16.0 compatible.

## 8.0.5

* const WrapSuper.

## 8.0.4

* Removed deprecated `TextOneLineEllipsisWithFade` widget. Please use `TextOneLine`
  instead.

## 7.0.1

* Fixed letter-spacing for TextOneLine, whe the style is defined inline.

## 7.0.0

* Flutter 3.3.0 (Dart 2.18.0).

* `TextOneLineEllipsisWithFade` deprecated. Please use `TextOneLine` instead.

## 6.1.1

* `KeyboardDismiss`.

## 6.0.0

* Flutter 3.0.

## 5.8.5

* `NonUniformOutlineInputBorder` and `NonUniformRoundedRectangleBorder` widgets.

## 5.7.1

* `CaptureGestures` widget.

## 5.6.1

* `Button` and `CircleButton` widgets.

## 5.5.0

* `SideBySide` widget.

## 5.4.1

* `MaskFunctionTextInputFormatter` input formatter (for `Text` widgets).

## 5.3.0-dev0

* `ColumnSuper` parameter: `removeChildrenWithNoHeight`.
  See <a href="https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_column_removing_zero_height.dart">
  this example</a>.

## 5.2.1

* `GlobalValueKey` and `GlobalStringKey`.

## 5.1.3

* Upgrade to Flutter 2.5.1

## 5.1.1

* Fixed alignment bug in `RowSuper` when `fill: true` and `MainAxisSize.max` and
  `Alignment.center`.

## 5.1.0

* `TimeBuilder` widget.

## 5.0.3

* `Box.copyWith()` method.

* Now `Box` can be changed by using the `operator +`. For example, to hide the
  box: `Box(...) + false;`. To change the box color: `Box(...) + Colors.green;`. To change
  the box
  padding: `Box(...) + Pad(all: 10);`. To substitute the box child:
  `Box(...) + Text('abc');`. To
  put a box inside another: `Box(...) + Box(...);`.

## 5.0.2

* Now `TextOneLine` is more similar to the native `Text` widget, in preparation for when
  https://github.com/flutter/flutter/issues/18761 is fixed. You probably won't notice the
  difference
  and may continue using it as usual.

## 5.0.1

* `showCupertinoDialogSuper`.

* The `onDismissed` callback parameter for `showDialogSuper` is called when the dialog is
  dismissed.
  That's still the case, but now that callback gets the `result` of the dialog, when the
  dialog is
  popped by `Navigator.of(context).pop(result)`. That way you can differentiate between
  the dialog
  being dismissed by an Ok or a Cancel button, for example. Note `result` is `null` when
  the dialog
  is dismissed by tapping the barrier or pressing BACK in Android. Example:

  ```                                                                             

showDialogSuper<int>(...
actions: [
ElevatedButton (onPressed: (){Navigator.pop (context, 1);}, child: const Text ("OK"),
ElevatedButton (onPressed: (){Navigator.pop (context, 2);}, child: const Text ("CANCEL"),        
]
...
onDismissed: (int? result) {
if (result == 1) print ("Pressed the OK button.");
else if (result == 2) print ("Pressed the CANCEL button.");
else if (result == null) print ("Dismissed with BACK or tapping the barrier.");  
});

  ```

## 4.0.10

* Fixed bug in `WrapSuper` intrinsic height.

## 4.0.9

* `showDialogSuper` method is identical to the native `showDialog`, except that it lets
  you define a
  callback for when the dialog is dismissed.

## 4.0.8

* Fixed important bug in `FitHorizontally` widget (and `RowSuper` when using the
  `fitHorizontally`
  parameter).

## 4.0.7

* `NormalizedOverflowBox` widget.

## 4.0.5

* `WrapSuper.wrapFit` parameter.
* `ButtonBarSuper` parameter.
* New examples:
  <a href="https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_wrap_super_fit.dart">
  WrapSuper WrapFit Example</a>
  and
  <a href="https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_button_bar_super.dart">
  ButtonBarSuper Example</a>

## 4.0.2

* `Pad.copyWith()`.

## 4.0.1

* Fixed NNBD problem: `TextOneLine` as child of an intrinsic size widget.

## 4.0.0

* Nullsafety.
* `RowSuper` horizontal alignment now applied when there are no `RowSpacer`s and
  `MainAxisSize`
  is `max`.

## 3.0.1

* Breaking change: The `Box` widget now has a `padding` parameter. I recommend you use it
  with the new `Pad` class. For example: `Box(padding: Pad(top: 4.0))`. The `Pad` class
  solves the verbosity problem, and having a `padding` parameter makes `Box` more
  compatible with `Container` (remember `Box` is like a `Container` which can be
  made `const`, so it's best if their parameters are not too different).

* The debugging constructors of the `Box` widget are now marked as deprecated so that you
  don't forget to remove them (they are not really deprecated).

## 2.0.1

* `Pad` class.

## 2.0.0

* Support for Flutter 1.22.

## 1.3.6

* Docs improvement.
* Fixed edge case for `RowSuper`.

## 1.3.4

* Docs improvement.

## 1.3.3

* RowSuper: `fill` parameter.

## 1.3.2

* `Delayed` widget.

## 1.2.0

* Breaking Change: `ColumnSuper` width is now the max intrinsic width of its children,
  just like a
  regular `Column`. To restore old
  behavior: `Container(width: double.infinity, child: ColumnSuper(...))`.
* Breaking Change: `RowSuper` height is now the max intrinsic height of its children, just
  like a
  regular `Row`. To restore old behavior:
  `Container(height: double.infinity, child: RowSuper(...))`
  .
* New examples:
  <a href="https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_column_super_playground.dart">
  ColumnSuper Playground</a>
  and
  <a href="https://github.com/marcglasberg/assorted_layout_widgets/blob/master/example/lib/main_row_super_playground.dart">
  RowSuper Playground</a>.

## 1.1.4

* Fix: `ColumnSuper` intrinsic height, and `RowSuper` intrinsic width.

## 1.1.3

* Fix: `WrapSuper` minimum raggedness algorithm now uses the correct
  JavaScript's `Number.MAX_SAFE_INTEGER`.
* Fix: Divide by zero conditions.

## 1.1.1

* Docs improvement.

## 1.1.0

* Upgraded to Flutter 1.17.

## 1.0.18

* `WrapSuper`.

## 1.0.15

* Box now has `vertical` and `horizontal` as constructor parameters.

## 1.0.14

* `TextOneLine` that fixes https://github.com/flutter/flutter/issues/18761.

## 1.0.13

* Alignment fix.

## 1.0.12

* `Box`.

## 1.0.10

* `FitHorizontally` widget.
* `RowSpacer` widget.

## 1.0.0

* `RowSuper` and `ColumnSuper` widgets.
