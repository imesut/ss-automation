# SS Automation

*A script set, for pipelining mobile app screenshot creation processi which includes Fastlane and Figma automations.*

**See it in action:**

Watch Fastlane Automation Video:

[![Fastlane Automation Video with no sound](https://img.youtube.com/vi/mCgwz7H1sYw/0.jpg)](https://www.youtube.com/watch?v=mCgwz7H1sYw)

Watch Figma Automation Video:

[![Figma Automation Video with no sound](https://img.youtube.com/vi/DpywUu2JvYk/0.jpg)](https://www.youtube.com/watch?v=DpywUu2JvYk)


# Summary of Steps

1. Create a UITest inside XCode and integrate fastlane's `snapshot()` method. An example added [here.](https://github.com/imesut/ss-automation/blob/main/testExample.swift)
2. Configure & run fastlane to get screenshots (below, **title A**)
3. Rename the output files to easily call from Figma
4. Prepare a responsive design template in Figma
5. Move files to Figma page
6. Run FigmaPlugin [(source here.)](https://github.com/imesut/ss-automation/tree/main/FigmaPlugin)
7. Export Outputs (below, **title B**)
8. Run `organize.sh` to have a folder structure

There is also a [blog post here]() which describes the process in detail.

## A. Configuring Fastlane

In Snapfile, I'm adding a single device and localized languages in my app.

```ruby
devices(["iPhone 16"])
languages(["ar", "en", "es", "fr", "id", "it", "ja", "ms", "pt", "ru", "th", "tr"])
concurrent_simulators(true)
output_directory("./screenshots")
clear_previous_screenshots(true)
```

In Fastfile, I'm adding localize_simulator and derived_data_path variables to use the same app and test target I've built in Xcode.

Fastfile

```ruby
default_platform(:ios)

platform :ios do
  desc "Generate new localized screenshots"
  lane :screenshots do
    capture_screenshots(
      workspace: "Swiper.xcworkspace",
      scheme: "UITests",
      test_without_building: true,
      derived_data_path: "..../Library/Developer/Xcode/DerivedData/..",
      skip_open_summary: true,
      localize_simulator: true,
      clean: false,
      headless: false,
      erase_simulator: false,
      reinstall_app: false,
      )
  end
end
```

Last thing is defining the bundle identifier.

Appfile
```ruby
app_identifier("imesut.yilmaz.me.swiper")
```

## B. Figma Workflow

I created Auto Layout frames in figma; when i resize the frame, content adapts to the frame and have desired arrangement. Some examples are below.

![A responsive layout example, cards are spaced in longer design, in the shorter screen, it became like a card deck.](img/responsive1.jpg)

A tall device like 6.9" iPhone and 5.5" inch one, has different spacing between cards.

Or when the content is important like below, auto layout can be started from bottom to top.

![Second responsive design example, where content aligned with the bottom of frame.](img/responsive5.jpg)


The plugin, looks for the texts and image files by their layer name, so it's required to have unique names in the files and match the names in plugin source code with layer names.

For example, `code.ts` matches the texts and images like below.

```ts
if (baseFrames.FRAME3) {
    let src = baseFrames.FRAME3

    await replaceTextInNode(
        findFirstLayerByName("text", src), locale["FRAME3_text"]
    );

    let originImage = findFirstLayerByName(locale.lang + "-7");
    if (originImage) {
        let ss = findFirstLayerByName("ss", src);
        await copyImageFillFromNode(originImage, ss as GeometryMixin);
    }
}
```

- It looks for a layer names as `text`in frame named `FRAME3`
- gets the new text value from an object named `locale` with key name `FRAME3_text`
- Then, it looks for an layer called `lang-7` which converted to locale names `en-7` / `tr-7` / etc. This layer should be an image object.
- After a null check, and ensuring that the image file existing, it gets the layer called `ss` inside frame `FRAME_3`.
- Then `copyImageFillFromNode()` method copies the fill style from `lang-7` and pastes that style to the image inside frame.
- **We don't copy the image**; because we desire to keep the effects and sizings of the image, so we're just copying **the fill of the image**, which is the visual of the image.

In this way, in each language iteration, we replace the image inside the frame, and get localized images too.

After running the script, we have 3 clusters in our page like the image below.

1. Raw images from fastlane (which is the localized images, and we renamed their layer names to match the script)
2. Template designs
3. Outputs, as framed together.

![Figma Page Example](img/figma_page.jpg)

After exporting frames inside the outputs, we can remove the raw and output layers. The total size of the file was around 500 mb in my case. So cleaning would serve better.

## C. Cleaning

Then `organize.sh` script can be called from bash / zsh, to move the output files into an organized place.

```bash
chmod +x organize.sh
./organize.sh
```
