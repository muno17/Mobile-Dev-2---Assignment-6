# Recipe App with On\-Device Machine Learning

A simple iOS recipe app built with SwiftUI and Apple's Vision framework.

Users pick a photo or screenshot of a recipe, and on-device text recognition reads the recipe text. They can then edit the text, add a title, and choose a category before saving it. Saved recipes appear as cards that can be filtered by category or favorites, and each recipe can be opened to view, edit, favorite, or delete it. Recipes are saved on the device with UserDefaults. If the title or recipe text is left empty, a message appears under that field and the recipe is not saved.

How to Run
1. Clone the repository and open the .xcodeproj file in Xcode.
2. Choose an iPhone simulator at the top of the window and press Run (Cmd+R). No extra setup or packages are needed.
3. To test scanning, save a screenshot of a recipe to your Mac, then drag it onto the simulator window to add it to Photos.
4. In the app, tap Add a Recipe, then Choose a Recipe Photo, and pick the image. The recipe text will fill in so it can be edited and saved.
