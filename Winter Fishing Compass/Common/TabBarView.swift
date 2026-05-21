import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color("iceTeal").opacity(0.15))
                .frame(height: 0.5)
            
            HStack(spacing: 0) {
                ForEach(TabItem.allCases, id: \.rawValue) { tab in
                    tabButton(tab)
                }
            }
            .padding(.top, 6)
            .padding(.bottom, 2)
            .padding(.horizontal, 8)
            
            Spacer(minLength: 0)
        }
        .frame(height: AppDimensions.tabBarHeight + safeAreaBottom)
        .background(
            ZStack {
                Color("deepNavy").opacity(0.95)
                TextureOverlay().opacity(0.2)
                LinearGradient(colors: [Color("cardBg").opacity(0.3), .clear], startPoint: .top, endPoint: .bottom)
            }
        )
    }
    
    private var safeAreaBottom: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }
    
    private func tabButton(_ tab: TabItem) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if selectedTab == tab {
                        Circle()
                            .fill(Color("iceTeal").opacity(0.15))
                            .frame(width: 40, height: 40)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: selectedTab == tab ? 20 : 18, weight: .semibold))
                        .foregroundColor(selectedTab == tab ? Color("iceTeal") : Color("steelBlue").opacity(0.6))
                        .scaleEffect(selectedTab == tab ? 1.1 : 1.0)
                }
                .frame(height: 32)
                
                Text(tab.title)
                    .font(.customFont(selectedTab == tab ? .customBold : .customRegular, size: 10))
                    .foregroundColor(selectedTab == tab ? Color("iceTeal") : Color("steelBlue").opacity(0.6))
            }
            .frame(maxWidth: .infinity)
        }
    }
}
