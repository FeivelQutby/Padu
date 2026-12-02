import SwiftUI

struct AppBackground: View {
    var body: some View {
        Image("bg")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }
}

#Preview {
    AppBackground()
}
