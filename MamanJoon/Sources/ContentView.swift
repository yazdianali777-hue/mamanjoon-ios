import SwiftUI

struct ContentView: View {
    var body: some View {
        // Full-screen WebView, no navigation chrome.
        // The bundled page uses viewport-fit=cover and CSS safe-area
        // insets, so it is safe to extend under the notch / home indicator.
        WebView()
            .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
