import XCTest

final class UITests: XCTestCase {
    var app: XCUIApplication!    
    var semiLeftButton : XCUIElement!
    ...
    
    @MainActor
    override func setUpWithError() throws {
        app = XCUIApplication()        
        semiLeftButton = app.buttons[ViewIdentifier.Button.Test.semileft.id]
        cardStack = app.otherElements[ViewIdentifier.Section.Card.cardStack.id]
        bottomBarButton = app.staticTexts[ViewIdentifier.Button.Navigation.bottomBar.id]
        ...
        continueAfterFailure = false
        setupSnapshot(app)
        app.launchArguments = [ 
            LaunchParameters.enableSwipeTestButtons.rawValue 
        ]
        app.launch()
    }
    
    @MainActor
    func testFirstScreenScreenshot() throws {
        let allPhotosButton = app.buttons[ViewIdentifier.Section.allPhotos.id]
        
        let exists = NSPredicate(format: "exists == true && hittable == true")
        expectation(for: exists, evaluatedWith: allPhotosButton, handler: nil)
        waitForExpectations(timeout: 10)

        snapshot("01 - HomePage")

        allPhotosButton.tap()
        snapshot("02 - SwiperView")
        
        if semiRightButton.waitForExistence(timeout: 5) {
            semiRightButton.tap()
            snapshot("03 - Right Swipe")
            likeButton.tap()
            ...
            cardStack.swipeDown()
            deleteButton.tap()
            ...            
            if bottomBarButton.waitForExistence(timeout: 5){
                bottomBarButton.tap()
                snapshot("06 - Hold & Keep Areas")
                
                if deleteAreaButton.waitForExistence(timeout: 5){
                    deleteAreaButton.tap()
                    
                    if reviewPage.waitForExistence(timeout: 5) {
                        snapshot("07 - Delete Area")
                    }   
                }   
            }            
        }
        app.terminate()
    }
}
