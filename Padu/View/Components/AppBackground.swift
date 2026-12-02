import SwiftUI

struct AppBackground: View {
    var body: some View {
        Image("bgLight")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }
}

#Preview {
    AppBackground()
}
