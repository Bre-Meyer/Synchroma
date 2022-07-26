# Synchroma

## Purpose
Synchroma is a fun and relaxing puzzle game where the objective is to rearrange color tiles to create a satisfying color gradient, known as a _chroma_. Any _chromas_ that have been started or completed are displayed on the homescreen. The _chromas_ on the homescreen can be tapped to display the _chroma_ in larger detail, as well as display the amount of swaps, or moves, taken on the _chroma_. The detail view for a _chroma_ also gives the user options to continue an incomplete _chroma_, replay a complete _chroma_, or delete the _chroma_. Each _chroma_ is algorithmically generated using unique colors and linear interpolation, so each user's _chroma_ collection is the only one just like it in existence. I've really enjoyed bringing this somewhat whimsical idea to life, and I really hope you get just as much enjoyment playing my little puzzle and building your own _chroma_ collection.

## Tutorial
- When you first launch Synchroma, you will be greeted with the homescreen in the empty state. There are no started or completed _chromas_ to display yet. Tap the big [+] button to get started!
- The [+] button will present the detail view of a newly generated _chroma_. From here you can choose to start the puzzle (by tapping "Play"), return to the homescreen (by tapping "Back"), or delete the _chroma_ (by tapping "Delete").
- If you choose to return to the homescreen without starting the _chroma_, the homescreen collection will remain empty. _Chromas_ are only added to the homescreen collection after they have been started. Tapping the [+] button will present the same _chroma_ detail view until you decide to delete the _chroma_.
- If you decide to delete the new _chroma_, you will be presented will a confimation alert to confirm the deletion of the _chroma_. Be careful! Each _chroma_ is completely unique and deletion cannot be undone. If you delete a _chroma_ before starting it, tapping the [+] button will generate a different new _chroma_ to present on the detail screen.
- If you decide to start the puzzle, the menu buttons will drop down and the _chroma_ will begin to shuffle. Black circles will appear centered on each of the four corner tiles. These circles signify locked tiles, which cannot be selected or swapped. Locked tiles will also be excluded from the scramble at the beginning of the puzzle. 
- After the _chroma_ is done scrambling the unocked tiles, a [down-arrow] button will appear in the top-right corner of the view. Using the [down-arrow] button will open the Options menu.
- When the _chroma_ has finished setting up the scrambled board, you can start solving the _chroma_ by swapping tiles. Tap a tile to select it. The tile will start to pulse to signify that it is selected. Tap the same tile again if you want to deselect it. Once you have a tile selected, you can tap on another tile to swap their positions. Locked tiles cannot be selected or swapped and will display a shake animation when tapped to signify this.
- When a swap finishes solving the puzzle, an alert will display to let you know that you have solved the _chroma_, and the amount of moves it took you to solve the puzzle. Tapping "Save and Exit" on the alert will return you to the homescreen, where the newly completed _chroma_ will be added as a thumbnail to your _chroma_ collection. 
- You can tap on the _chroma_ thumbnail to open the detail view for that _chroma_. This detail view will allow you to view the amount of moves it took to solve, replay the puzzle, or delete the _chroma_ from your collection.
- While solving an incomplete _chroma_, you can view the amount of moves taken so far at any time by using the [down-arrow] button to access the Options menu.
- The Options menu also gives you the ability to delete the _chroma_, restart the puzzle, save your progress, and exit to the home screen. Confirmation dialogues will present for deleting the _chroma_, exiting with unsaved progress, and when you save your progress without exiting to the homescreen.
- Exiting to the homescreen from an incomplete _chroma_ with saved progress will add a thumbnail for the incomplete _chroma_ to your homescreen collection. Tapping this thumbnail will present the detail view where you can continue solving the _chroma_.
- The homescreen collection will display your _chroma_ thumbnails in rows of three, with the [+] button in the left-most position in the top-most row. 
- The last row of the collection will resize the thumnails to fill the availble space if there are less than three thumbnails. 
- New _chromas_ will be added to the position directly to the right of the [+] button.
- As your _chroma_ collection get larger, the view will be able to scroll to accomodate.
- You can use the [+] button at any time to generate a new _chroma_ to add to your collection. Remember, if you return from the detail view of the new _chroma_ to the homescreen without deleting the _chroma_, the same _chroma_ will present in the detail view of the [+] button until you delete it. This is so if you accidentally hit back on a particularly pretty _chroma_ all is not lost and you can still play that level.
- Synchroma has persistent storage. You can exit the app and when you next return, your _chroma_ collection will be in the same state of the time it was last saved or a _chroma_ was removed from the collection.
- I think that's about it... It not a super complex app but I had fun doing it especially with the color maths. You just kinda solve color puzzles and they go on the homescreen.

## Documenation
- To be honest, I am not entirely sure how to document code well outside of doc comments so I am going to provide a brief explanation here, and the rest of the documentaion will be done via code comments.
- Synchroma is developed in SwiftUI and utilizes Combine, MVVM design patterns, dependency injection, and delegation.

### App
- `Synchroma.swift`
  - This is the top-level structure for the app. All it does is set the first view of the app.

### Models
- `ChromaColor.swift`
  - A representation of a color using rgb values.
  - `hue`: a computed variable representing the hue created by the rgb values
  - `random()`: a static function that returns a new `ChromaColor` instance with random rgb values. `random()` will never return rgb values that represent white or black.
- `ChromaModel.swift`
  - A representation of a _chroma_ puzzle. Uses linear interpolation to calculate the rgb values for a gradient. between four colors provided for the corners. 
  - `random()`: a static function that returns a new `ChromaModel` instance. The new instance will contain a random `ChromaColor` for each of its color stops, 5 rows, 5 columns, and the corner tiles will be locked.

### Views
- `SynchromaAppView.swift`
  - A view for the home screen collection. All logic provided by `SynchromaAppViewModel`
- `ChromaGrid.swift`
  - A view that displays the playable puzzle grid of a _chroma_. All logic is sourced from `ChromaLevelViewModel`, which is depency injected.
- `ChromaThumnail.swift`
 - A view that displays an uneditable color grid. A grid of type `[[ChromaColor?]]` is injected to provide necessary data.
- `ChromaLevel.swift`
 - A view that displays the puzzle interface for a _chroma_. A `ChromaModel` and a `ChromaLevelDelegate` are injected to create a `ChromaLevelViewModel`, which provides the logic and state changes for the view.

### ViewModels
- `ChromaLevelViewModel.swift`
  - The view model representing the state of a `ChromaLevel` view and it's associated `ChromaGrid`. Includes logic for presenting alerts, shuffling the grid, managing the play state, swapping tiles, etc.
  - Does not handle saving directly. Instead, passes the responsibility of saving data to a delegate.
- `SynchromaAppViewModel.swift`
  - The view model representing the state of a `SynchromaAppView`. Includes properties for the _chroma_ collection and the next _chroma_ to present. Includes logic for saving and deleting _chromas_ to and from app storage.
  - conforms to `ChromaLevelDelegate` to handle save progress on a `ChromaLevel`

### Extensions
- `Color + Extensions.swift`
  - Adds functionality to intialize a SwiftUI `Color` from an optional `ChromaColor`
- `Array + Extensions.swift`
  - Adds functionality to split an array into an array of arrays of a particular size. Useful for grids or collection style views.
