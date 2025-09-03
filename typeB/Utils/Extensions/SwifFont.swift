import SwiftUI

// MARK: - LexendDeca Fonts

extension Font {
    static func lexendDecaRegular(size: CGFloat) -> Font {
        return Font.custom("LexendDeca-Regular", size: size)
    }
    
    static func lexendDecaMedium(size: CGFloat) -> Font {
        return Font.custom("LexendDeca-Medium", size: size)
    }
    
    static func lexendDecaSemiBold(size: CGFloat) -> Font {
        return Font.custom("LexendDeca-SemiBold", size: size)
    }
}

// MARK: - View Modifier Extensions

extension View {
    // MARK: - Titles

    func appTitle() -> some View {
        self.font(.lexendDecaSemiBold(size: 32))
    }
    
    func largeTitle() -> some View {
        self.font(.lexendDecaSemiBold(size: 28))
    }
    
    // MARK: - Headlines

    func h1() -> some View {
        self.font(.lexendDecaSemiBold(size: 24))
    }
    
    func h2() -> some View {
        self.font(.lexendDecaMedium(size: 22))
    }
    
    func h3() -> some View {
        self.font(.lexendDecaMedium(size: 20))
    }
    
    func headline() -> some View {
        self.font(.lexendDecaMedium(size: 18))
    }
    
    // MARK: - Body Text

    func bodyText() -> some View {
        self.font(.lexendDecaRegular(size: 16))
    }
    
    func bodyLarge() -> some View {
        self.font(.lexendDecaRegular(size: 18))
    }
    
    func bodySmall() -> some View {
        self.font(.lexendDecaRegular(size: 14))
    }
    
    // MARK: - UI Elements

    func buttonText() -> some View {
        self.font(.lexendDecaMedium(size: 18))
    }
    
    func buttonSmall() -> some View {
        self.font(.lexendDecaMedium(size: 16))
    }
    
    func tabText() -> some View {
        self.font(.lexendDecaRegular(size: 12))
    }
    
    func navTitle() -> some View {
        self.font(.lexendDecaMedium(size: 20))
    }
    
    // MARK: - Small Text

    func caption() -> some View {
        self.font(.lexendDecaRegular(size: 12))
    }
    
    func footnote() -> some View {
        self.font(.lexendDecaRegular(size: 10))
    }
    
    // MARK: - Custom Sizes (if you need specific sizes)

    func lexendRegular(_ size: CGFloat) -> some View {
        self.font(.lexendDecaRegular(size: size))
    }
    
    func lexendMedium(_ size: CGFloat) -> some View {
        self.font(.lexendDecaMedium(size: size))
    }
    
    func lexendSemiBold(_ size: CGFloat) -> some View {
        self.font(.lexendDecaSemiBold(size: size))
    }
}
