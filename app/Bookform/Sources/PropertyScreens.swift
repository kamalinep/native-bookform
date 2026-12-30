import SwiftUI
import MapKit

// The property page, rebuilt natively from Amber's mobile property page
// (amber-user-website: src/pages/PropertyPage/PropertyPage.tsx), section by section, in the same order.
// Content is Vega's as served on staging; a few staging test strings are swapped for real-looking copy.

// MARK: - Look

enum PDP {
    static let page = Color(hex: 0xD1D5DB)
    static let border = Color(hex: 0xE5E7EB)
    static let cardEdge = Color(hex: 0xF3F4F6)
    static let text = Color(hex: 0x111928)
    static let text2 = Color(hex: 0x374151)
    static let sub = Color(hex: 0x6B7280)
    static let green = Color(hex: 0x057A55)
    static let greenText = Color(hex: 0x046C4E)
    static let star = Color(hex: 0x0E9F6E)
    static let greenSoft = Color(hex: 0xE9F9F2)
    static let pinkTint = Color(hex: 0xFFF3F9)
    static let gold = Color(hex: 0xB7862C)
    static let cream = Color(hex: 0xFFF5E6)
    static let pinkSoft = Color(hex: 0xFFF4F6)
    static let brandGradient = LinearGradient(colors: [Color(hex: 0xE53863), Color(hex: 0xFF5779), Color(hex: 0xE53863)],
                                              startPoint: .bottomLeading, endPoint: .topTrailing)
}

// MARK: - Rooms

struct RoomFeature: Hashable {
    let icon: String
    let label: String
}

struct RoomType: Identifiable {
    let id: String
    let name: String
    let kind: String
    let images: [String]
    let weekly: Int
    let availableFrom: String?          // nil means sold out
    let weeks: Int
    let moveIn: String                  // as the bookform shows it
    let moveOut: String
    let features: [RoomFeature]
    var soldOut: Bool { availableFrom == nil }

    static let ensuite = RoomFeature(icon: "square.split.2x1", label: "Ensuite")
    static let studio = RoomFeature(icon: "square.split.bottomrightquarter", label: "Studio")
    static let privateRoom = RoomFeature(icon: "bed.double", label: "Private Room")
    static let entirePlace = RoomFeature(icon: "checkmark.seal", label: "Entire Place")
    static let privateBath = RoomFeature(icon: "shower", label: "Private Bathroom")
    static let sharedKitchen = RoomFeature(icon: "frying.pan", label: "Shared Kitchen")
    static let privateKitchen = RoomFeature(icon: "frying.pan", label: "Private Kitchen")
    static func size(_ s: String) -> RoomFeature { RoomFeature(icon: "ruler", label: s) }

    static let vega: [RoomType] = [
        RoomType(id: "deluxe", name: "Deluxe Ensuite", kind: "Ensuite", images: ["Room-deluxe1", "Room-deluxe2"],
                 weekly: 395, availableFrom: "15 Oct, 2025", weeks: 51, moveIn: "15 Oct 2025", moveOut: "6 Oct 2026",
                 features: [ensuite, privateRoom, privateBath, size("18 sqm")]),
        RoomType(id: "dda", name: "DDA Deluxe Ensuite", kind: "Ensuite", images: ["Room-dda"],
                 weekly: 340, availableFrom: nil, weeks: 51, moveIn: "", moveOut: "",
                 features: [ensuite, privateRoom, privateBath, sharedKitchen]),
        RoomType(id: "bronze", name: "Bronze Studio", kind: "Studio", images: ["Room-bronze"],
                 weekly: 480, availableFrom: "1 Dec, 2025", weeks: 51, moveIn: "1 Dec 2025", moveOut: "22 Nov 2026",
                 features: [studio, entirePlace, privateBath, size("15 sqm")]),
        RoomType(id: "gold", name: "Gold Studio", kind: "Studio", images: ["Room-gold", "Room-deluxe2"],
                 weekly: 505, availableFrom: "1 Oct, 2026", weeks: 51, moveIn: "1 Oct 2026", moveOut: "22 Sep 2027",
                 features: [studio, entirePlace, privateBath, privateKitchen, size("22 sqm")]),
        RoomType(id: "silver", name: "Silver Studio", kind: "Studio", images: ["Room-silver"],
                 weekly: 200, availableFrom: nil, weeks: 51, moveIn: "", moveOut: "",
                 features: [studio, entirePlace, privateBath, privateKitchen,
                            RoomFeature(icon: "building.2", label: "Floor 7"), size("20 sqft")]),
    ]
}

// MARK: - Page

struct PropertyView: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(Look.self) var look
    @State var offset: CGFloat = 0
    @State var photo = 0
    @State var liked = false
    @State var section = "overview"

    let heroHeight: CGFloat = 330
    let sections: [(title: String, id: String)] = [
        ("Overview", "overview"), ("Offers", "offers"), ("Description", "about"), ("Video Tours", "videos"),
        ("Amenities", "amenities"), ("Room Types", "rooms"), ("House Rules", "rules"), ("Payment and Fees", "fees"),
        ("Neighbourhood", "neighbourhood"), ("Meet the Residents", "residents"), ("Map", "map"),
        ("Reviews", "reviews"), ("Price Trend", "trend"),
    ]

    func jump(_ id: String, _ proxy: ScrollViewProxy) {
        section = id
        withAnimation(.easeInOut(duration: 0.4)) { proxy.scrollTo(id, anchor: .top) }
    }
    var scrolled: Bool { offset > heroHeight - 90 }

    var body: some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            ScrollViewReader { proxy in
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(spacing: 8) {
                            PDPHero(height: heroHeight + top, pull: max(0, -offset), photo: $photo)
                            PDPTopCard { jump("map", proxy) }
                                .pdpAnchor("overview", current: $section)
                                .padding(.top, -40)
                            PDPOffers().pdpAnchor("offers", current: $section)
                            PDPGuarantee()
                            PDPAbout().pdpAnchor("about", current: $section)
                            PDPCopilot()
                            PDPVideos().pdpAnchor("videos", current: $section)
                            PDPAmenities().pdpAnchor("amenities", current: $section)
                            PDPRooms { book($0) }.pdpAnchor("rooms", current: $section)
                            PDPHouseRules().pdpAnchor("rules", current: $section)
                            PDPPaymentFees().pdpAnchor("fees", current: $section)
                            PDPNeighbourhood().pdpAnchor("neighbourhood", current: $section)
                            PDPResidents().pdpAnchor("residents", current: $section)
                            PDPMap().pdpAnchor("map", current: $section)
                            PDPReviews().pdpAnchor("reviews", current: $section)
                            PDPPriceTrend { jump("rooms", proxy) }.pdpAnchor("trend", current: $section)
                            Text("Prototype · content from staging")
                                .font(.sauce(size: 12)).foregroundStyle(PDP.sub)
                                .padding(.vertical, 16)
                        }
                    }
                    .background(PDP.page)
                    .coordinateSpace(name: "pdp")
                    .onScrollGeometryChange(for: CGFloat.self) { g in
                        g.contentOffset.y + g.contentInsets.top
                    } action: { _, value in
                        offset = value
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        PDPBottomBar(
                            viewRooms: { jump("rooms", proxy) },
                            enquire: { nav.enquire(look.direction) })
                    }
                    .ignoresSafeArea(edges: .top)

                    topBar(proxy)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay { BookSheet() }
        .overlay { BookLayers() }
        .task {
            // Testing shortcut: launch with -openBook to start on step 1 of the sheet.
            // Launch shortcuts run once per launch, not every time the property page comes back into view.
            guard !LaunchShortcuts.used else { return }
            LaunchShortcuts.used = true
            let args = ProcessInfo.processInfo.arguments
            // Testing shortcut: -openLead opens the lead form in the chosen direction (-fillLead fills it in).
            if args.contains("-openLead"), nav.path.isEmpty {
                try? await Task.sleep(for: .seconds(0.6))
                nav.enquire(look.direction)
            }
            // v19: -openStep N opens the v19 flow at N (1 room sheet … 6 Check, 7 Payment, 8 Confirming, 9 Booked) with sample answers.
            if look.direction.isSheet, let i = args.firstIndex(of: "-openStep"), i + 1 < args.count, let n = Int(args[i + 1]) {
                try? await Task.sleep(for: .seconds(0.8))
                // -empty: only the contact details are there, to see what Save says.
                booking.fillSample(upTo: args.contains("-empty") ? 1 : max(n - 1, 1))
                nav.detailsCarried = true
                // The final design pays on a sheet over Check your details, so 7 opens that.
                nav.opensCard = look.direction.isFinal && n == 7
                nav.openSheet(at: nav.opensCard ? V19.check : n)
                return
            }
            if args.contains("-openBook"), nav.sheetStep == nil, let room = RoomType.vega.first {
                try? await Task.sleep(for: .seconds(0.8))
                book(room)
                // Screenshot shortcut: -openStep N fills sample answers for the steps before N and opens step N (6 = Check and pay).
                // -fromLead: arrive the way the lead form hands off, details already filled, starting at step 2.
                if args.contains("-fromLead") {
                    booking.fillSample(upTo: 1)
                    nav.detailsCarried = true
                    if !args.contains("-openStep") { nav.goSheet(2) }
                }
                if let i = args.firstIndex(of: "-openStep"), i + 1 < args.count, let n = Int(args[i + 1]), n > 1 {
                    booking.fillSample(upTo: n - 1)
                    booking.pillsShown = min(n - 1, 4)
                    if n >= 6 { nav.closeSheet(); nav.path = [.review] } else { nav.goSheet(n) }
                }
            }
        }
        .onChange(of: scrolled) { _, s in StatusBarHost.current?.lightContent = !s }
        .onChange(of: nav.sheetStep == nil) { _, closed in if closed { StatusBarHost.current?.lightContent = !scrolled } }
        .onAppear { StatusBarHost.current?.lightContent = !scrolled }
    }

    func book(_ r: RoomType) {
        booking.room = r.name
        booking.weekly = "£\(r.weekly)"
        booking.weeks = r.weeks
        booking.moveIn = r.moveIn
        booking.moveOut = r.moveOut
        booking.roomImage = r.images[0]
        booking.pillsShown = 0
        if look.direction.isSheet {
            // v19: Book on a room means the room is picked, so the bookform starts on Details.
            nav.detailsCarried = true
            nav.openSheet(at: 2)
            return
        }
        nav.detailsCarried = false
        nav.openSheet()
    }

    func topBar(_ proxy: ScrollViewProxy) -> some View {
        ZStack(alignment: .top) {
            if scrolled {
                VStack(spacing: 0) {
                HStack(spacing: 8) {
                    PlainIcon(icon: "chevron.left") { toast.show("Goes back to search results", icon: "info.circle.fill") }
                    Text("\(Prototype.property), London").font(.sauce(size: 17, weight: .semibold)).foregroundStyle(PDP.text)
                    Spacer()
                    PlainIcon(icon: "magnifyingglass") { toast.show("Opens search", icon: "info.circle.fill") }
                    ShareLink(item: "Have a look at \(Prototype.property), London on Amber") {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 17, weight: .medium))
                            .foregroundStyle(PDP.text).frame(width: 36, height: 36)
                    }
                    PlainIcon(icon: liked ? "heart.fill" : "heart", tint: liked ? Theme.brand : PDP.text) { like() }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 4)
                Rectangle().fill(Color(hex: 0xD1D5DB)).frame(height: 1)
                ScrollViewReader { tabs in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 22) {
                            ForEach(sections, id: \.id) { t in
                                Button { Haptics.tap(); jump(t.id, proxy) } label: {
                                    VStack(spacing: 8) {
                                        Text(t.title)
                                            .font(.sauce(size: 14, weight: section == t.id ? .semibold : .regular))
                                            .foregroundStyle(section == t.id ? Theme.brand : PDP.text2)
                                        Rectangle().fill(section == t.id ? Theme.brand : .clear).frame(height: 2.5)
                                    }
                                    .fixedSize()
                                }
                                .buttonStyle(.plain)
                                .id("tab-" + t.id)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                    }
                    .onChange(of: section) { _, id in withAnimation { tabs.scrollTo("tab-" + id, anchor: .center) } }
                    .onAppear { tabs.scrollTo("tab-" + section, anchor: .center) }
                }
                }
                .background(Color.white.ignoresSafeArea(edges: .top))
                .overlay(alignment: .bottom) { Rectangle().fill(PDP.border).frame(height: 1) }
                .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                HStack(spacing: 10) {
                    WhiteCircle(icon: "chevron.left") { toast.show("Goes back to search results", icon: "info.circle.fill") }
                    Spacer()
                    WhiteCircle(icon: "magnifyingglass") { toast.show("Opens search", icon: "info.circle.fill") }
                    ShareLink(item: "Have a look at \(Prototype.property), London on Amber") { WhiteCircleLabel(icon: "square.and.arrow.up") }
                    WhiteCircle(icon: liked ? "heart.fill" : "heart", tint: liked ? Theme.brand : PDP.text) { like() }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: scrolled)
    }

    func like() {
        Haptics.tap()
        withAnimation(.spring(duration: 0.3)) { liked.toggle() }
        toast.show(liked ? "Saved to your shortlist" : "Removed from your shortlist", icon: liked ? "heart.fill" : "heart")
    }
}

// MARK: - Hero gallery

struct PDPHero: View {
    @Environment(ToastCenter.self) var toast
    let height: CGFloat
    let pull: CGFloat
    @Binding var photo: Int
    let photos = ["Room-dda", "Room-deluxe1", "Room-deluxe2", "Room-bronze", "Room-gold", "Room-silver"]

    var body: some View {
        TabView(selection: $photo) {
            ForEach(photos.indices, id: \.self) { i in
                Color.clear
                    .overlay { Image(photos[i]).resizable().scaledToFill() }
                    .clipped()
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: height + pull)
        .padding(.top, -pull)
        .overlay(alignment: .top) {
            LinearGradient(colors: [.black.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 120).allowsHitTesting(false)
        }
        .overlay(alignment: .bottom) {
            HStack(alignment: .center) {
                HStack(spacing: 5) {
                    ForEach(photos.indices, id: \.self) { i in
                        Capsule().fill(.white.opacity(i == photo ? 1 : 0.6))
                            .frame(width: i == photo ? 16 : 6, height: 6)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: photo)
                Spacer()
                HStack(spacing: 2) {
                    Text("Photos").font(.sauce(size: 13, weight: .semibold)).foregroundStyle(PDP.text)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(.white, in: Capsule())
                    Button("Video Tours") { toast.show("Video tours open the video player", icon: "play.circle.fill") }
                        .padding(.horizontal, 6)
                    Button("3D Views") { toast.show("3D views open the virtual tour", icon: "view.3d") }
                        .padding(.horizontal, 6)
                    Rectangle().fill(.white.opacity(0.4)).frame(width: 1, height: 16)
                    Text("\(photo + 1)/38").padding(.horizontal, 8)
                }
                .font(.sauce(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(3)
                .background(.black.opacity(0.72), in: Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 56)
        }
    }
}

// MARK: - Top card

struct PDPTopCard: View {
    @Environment(ToastCenter.self) var toast
    let viewMap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("Home")
                        Text("/").foregroundStyle(PDP.sub)
                        Text("United Kingdom")
                        Text("/").foregroundStyle(PDP.sub)
                        Text("London")
                    }
                    .font(.sauce(size: 13, weight: .medium))
                    .foregroundStyle(Theme.brand)
                    .lineLimit(1)
                    Text("\(Prototype.property), London").font(.sauce(size: 22, weight: .heavy)).foregroundStyle(PDP.text)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("From").font(.sauce(size: 12)).foregroundStyle(PDP.sub)
                    Text("£395").font(.sauce(size: 22, weight: .bold)).foregroundStyle(PDP.text)
                    Text("per week").font(.sauce(size: 12)).foregroundStyle(PDP.sub)
                }
            }
            Text("6, Miles St, London, SW8 1RZ, United Kingdom")
                .font(.sauce(size: 14)).foregroundStyle(PDP.sub)
                .padding(.top, 6)

            Button { toast.show("Opens all reviews", icon: "star.fill") } label: {
                HStack(spacing: 8) {
                    RatingBadge()
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(PDP.sub)
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 14)

            DashedLine().padding(.vertical, 14)

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(hex: 0xE6EEF6))
                    Image(systemName: "mappin.circle.fill").font(.system(size: 22)).foregroundStyle(Theme.brand)
                }
                .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text("2.0 mi from London City Center").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(PDP.text)
                    HStack(spacing: 8) {
                        Label("12min", systemImage: "tram.fill")
                        Label("20min", systemImage: "bus.fill")
                        Label("46min", systemImage: "figure.walk")
                    }
                    .labelStyle(TightLabel())
                    .font(.sauce(size: 12))
                    .foregroundStyle(PDP.sub)
                }
                Spacer(minLength: 4)
                Button("View map", action: viewMap)
                    .font(.sauce(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.brand)
            }

            HStack(spacing: 8) {
                FactTile(icon: "building.2", text: "831 Total Units")
                FactTile(icon: "arrow.up.to.line", text: "Highest Floor 37")
                FactTile(icon: "hammer", text: "Built in 2021")
            }
            .padding(.top, 14)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([("Chelsea College Of Arts", "0.53 Mi"), ("University Of Wales Trinity Sai…", "0.7 Mi"),
                             ("City And Guilds Of London Art S…", "0.8 Mi"), ("Italia Conti Academy", "1.19 Mi"),
                             ("Morley College", "1.23 Mi")], id: \.0) { uni in
                        HStack(spacing: 6) {
                            Image(systemName: "graduationcap").font(.system(size: 12))
                            Text(uni.0).font(.sauce(size: 12, weight: .medium))
                            Text("| \(uni.1)").font(.sauce(size: 12)).foregroundStyle(PDP.sub)
                        }
                        .foregroundStyle(PDP.text2)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(Theme.soft, in: Capsule())
                    }
                }
            }
            .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    TagChip(text: "Save up to £500", icon: "tag.fill", tint: PDP.green, fill: PDP.greenSoft)
                    TagChip(text: "No Visa No Pay", icon: "checkmark.shield", tint: PDP.text2, fill: .white)
                    TagChip(text: "Dual Occupancy", icon: "person.2", tint: PDP.text2, fill: .white)
                    TagChip(text: "No Pets", icon: "pawprint", tint: PDP.text2, fill: .white)
                }
            }
            .padding(.top, 10)
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(PDP.border))
        .shadow(color: .black.opacity(0.08), radius: 8, y: -4)
        .padding(.horizontal, 8)
    }
}

// MARK: - Offers

struct PDPOffers: View {
    @Environment(ToastCenter.self) var toast
    @State var all = false
    let offers = ["Get A Cashback Of 200 GBP On Booking With Amber!",
                  "£20 cashback when you book on the app",
                  "Save up to £500 on selected rooms"]
    let more = ["Lowest price guaranteed, or we match it",
                "Free airport pickup with amber+"]

    var body: some View {
        SectionCard(title: "Offers") {
            VStack(alignment: .leading, spacing: 0) {
                (Text("Save up to ") + Text("£928").bold() + Text(" + Unlock Up to ") + Text("£300").bold() + Text(" in Extra Benefits"))
                    .font(.sauce(size: 14, weight: .medium))
                    .foregroundStyle(PDP.greenText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(LinearGradient(colors: [PDP.greenSoft, .white], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color(hex: 0x84E1BC), style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
                    .padding(.bottom, 4)

                ForEach(all ? offers + more : offers, id: \.self) { o in
                    Button { toast.show("Opens the offer's terms", icon: "tag.fill") } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "tag").font(.system(size: 16)).foregroundStyle(Theme.brand)
                                .frame(width: 30, height: 30)
                                .background(Theme.brandSubtle, in: Circle())
                            Text(o).font(.sauce(size: 14)).foregroundStyle(PDP.text2).multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(PDP.sub)
                        }
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) { Rectangle().fill(PDP.border).frame(height: 1) }
                    }
                    .buttonStyle(.plain)
                }
                MoreButton(title: all ? "View Less" : "View All", open: all) {
                    withAnimation(.easeInOut(duration: 0.25)) { all.toggle() }
                }
            }
        }
    }
}

// MARK: - amber guarantee

struct PDPGuarantee: View {
    @Environment(ToastCenter.self) var toast

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: -4) {
                    Text("amber").font(.sauce(size: 15, weight: .semibold))
                    Text("guarantee").font(.sauce(size: 24, weight: .heavy)).italic()
                }
                .foregroundStyle(LinearGradient(colors: [Color(hex: 0xC9973A), Color(hex: 0x9A6B1E)], startPoint: .top, endPoint: .bottom))
                Spacer()
                Button { toast.show("Explains the amber guarantee", icon: "info.circle.fill") } label: {
                    HStack(spacing: 4) {
                        Text("Know more")
                        Image(systemName: "arrow.right").font(.system(size: 11, weight: .semibold))
                    }
                    .font(.sauce(size: 13, weight: .medium))
                    .foregroundStyle(PDP.text2)
                }
            }
            HStack(alignment: .top, spacing: 4) {
                GuaranteeItem(icon: "calendar", title: "Instant\nBooking")
                GuaranteeItem(icon: "percent", title: "Lowest Price\nGuaranteed")
                GuaranteeItem(icon: "checkmark.shield.fill", title: "Verified\nProperties")
                GuaranteeItem(icon: "phone.fill", title: "24/7 Personal\nAssistance")
            }
            Rectangle().fill(PDP.gold.opacity(0.2)).frame(height: 1)
            HStack(spacing: 8) {
                HStack(spacing: -8) {
                    ForEach([0xF9A8D4, 0xFCD34D, 0x93C5FD], id: \.self) { c in
                        Image(systemName: "person.fill").font(.system(size: 11)).foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Color(hex: UInt32(c)), in: Circle())
                            .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                    }
                }
                (Text("Shortlisted by ") + Text("13+").bold() + Text(" students"))
                    .font(.sauce(size: 13)).foregroundStyle(PDP.text2)
            }
        }
        .padding(16)
        .background(LinearGradient(colors: [PDP.cream, .white], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(PDP.border))
        .padding(.horizontal, 8)
    }
}

struct GuaranteeItem: View {
    let icon: String
    let title: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(PDP.text)
                .frame(width: 44, height: 44)
                .background(.white, in: Circle())
                .overlay(Circle().strokeBorder(PDP.gold.opacity(0.35)))
            Text(title).font(.sauce(size: 12)).foregroundStyle(PDP.text2)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - About

struct PDPAbout: View {
    @State var open = false
    var body: some View {
        SectionCard(title: "About the Property") {
            VStack(alignment: .leading, spacing: 14) {
                Text("\(Prototype.property) is a 37-floor student building in Vauxhall, a short walk from the river and a few minutes from central London by tube or bus. Every room comes furnished, with bills included. Residents share a cinema room, gym, games room, lounge and quiet study rooms, and the building has 24-hour security and CCTV. Most London universities are under 30 minutes away.")
                    .font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                    .lineLimit(open ? nil : 3)
                Button { withAnimation(.easeInOut(duration: 0.25)) { open.toggle() } } label: {
                    HStack(spacing: 4) {
                        Text(open ? "Show less" : "Show more")
                        Image(systemName: open ? "chevron.up" : "chevron.right").font(.system(size: 12, weight: .semibold))
                    }
                    .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(Theme.brand)
                }
            }
        }
    }
}

// MARK: - Ask Copilot (SmartQuestions)

struct PDPCopilot: View {
    @Environment(ToastCenter.self) var toast
    @State var question = ""
    let rows = [["When is the earliest I can move in?", "Are bills included in the rent?", "Is there a gym?"],
                ["How far is the nearest tube station?", "Can I pay rent monthly?", "Do I need a UK guarantor?"]]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.brand)
                Text("Ask Copilot about this property").font(.sauce(size: 14, weight: .bold)).foregroundStyle(Color(hex: 0x1F2A37))
            }
            HStack(spacing: 8) {
                TextField("Ask Anything...", text: $question)
                    .font(.sauce(size: 14))
                    .submitLabel(.send)
                    .onSubmit { ask(question) }
                Button { ask(question) } label: {
                    Image(systemName: "paperplane.fill").font(.system(size: 13)).foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(question.isEmpty ? Color(hex: 0xE5E7EB) : Theme.brand, in: Circle())
                }
            }
            .padding(.leading, 14).padding(.trailing, 4).padding(.vertical, 4)
            .background(.white, in: Capsule())
            .overlay(Capsule().strokeBorder(Color(hex: 0xEC919C)))
            .padding(4)
            .background(Theme.brandSubtle, in: Capsule())
            ForEach(rows.indices, id: \.self) { r in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(rows[r], id: \.self) { q in
                            Button { ask(q) } label: {
                                HStack(spacing: 6) {
                                    Text(q).font(.sauce(size: 13)).foregroundStyle(PDP.text2)
                                    Image(systemName: "arrow.up.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(PDP.sub)
                                }
                                .padding(.horizontal, 12).frame(height: 34)
                                .background(Color(hex: 0xF3F4F6), in: UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 17, topTrailingRadius: 0))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(16)
        .pdpCard()
    }

    func ask(_ q: String) {
        guard !q.isEmpty else { return }
        toast.show("Opens Amber Copilot with your question", icon: "sparkles")
        question = ""
    }
}

// MARK: - Video tours

struct PDPVideos: View {
    @Environment(ToastCenter.self) var toast
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Step inside the property?").font(.sauce(size: 17, weight: .semibold)).foregroundStyle(.white)
                Text("Experience the place with a virtual walkthrough.").font(.sauce(size: 13)).foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(["Room-gold", "Room-deluxe2", "Room-bronze"], id: \.self) { img in
                        Button { toast.show("Plays the video tour", icon: "play.circle.fill") } label: {
                            Color.clear.frame(width: 290, height: 168)
                                .overlay { Image(img).resizable().scaledToFill() }
                                .overlay { Color.black.opacity(0.25) }
                                .overlay { Image(systemName: "play.circle").font(.system(size: 40, weight: .light)).foregroundStyle(.white) }
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
        .background(LinearGradient(colors: [Color(hex: 0x15161A), Color(hex: 0x4A3B24)], startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 8)
    }
}

// MARK: - Amenities

struct PDPAmenities: View {
    @Environment(ToastCenter.self) var toast
    let groups: [(String, [(String, String)])] = [
        ("Shared Community And Utilities", [("film", "Cinema room"), ("books.vertical", "Study Room"),
                                            ("sofa", "Lounge"), ("gamecontroller", "Games Room"),
                                            ("wifi", "WiFi"), ("fork.knife", "Private dining area")]),
        ("Fitness And Recreation", [("dumbbell", "Gym")]),
        ("Security", [("lock.doc", "Contents Insurance"), ("video", "CCTV"), ("person.badge.shield.checkmark", "24 hr security and CCTV")]),
    ]

    var body: some View {
        SectionCard(title: "Amenities", contentPadding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(groups, id: \.0) { g in
                    VStack(alignment: .leading, spacing: 14) {
                        Text(g.0).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(PDP.text2)
                        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], spacing: 14) {
                            ForEach(g.1, id: \.1) { a in
                                HStack(spacing: 10) {
                                    Image(systemName: a.0).font(.system(size: 16)).foregroundStyle(Color(hex: 0x1E3A8A)).frame(width: 22)
                                    Text(a.1).font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .overlay(alignment: .bottom) { Rectangle().fill(PDP.border).frame(height: 1) }
                }
                MoreButton(title: "View all amenities (15)", open: false) {
                    toast.show("Opens all 15 amenities", icon: "list.bullet")
                }
                .padding(.bottom, 4)
            }
        }
    }
}

// MARK: - Room types

struct PDPRooms: View {
    @Environment(ToastCenter.self) var toast
    let book: (RoomType) -> Void
    @State var tab = "All"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Room Types (14)").font(.sauce(size: 18, weight: .semibold)).foregroundStyle(PDP.text)
                Spacer()
                Image(systemName: "info.circle").font(.system(size: 17)).foregroundStyle(PDP.text2)
            }
            .padding(16)
            Rectangle().fill(PDP.border).frame(height: 1)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["Stay Duration", "Move in Month", "Room Type", "Dual Occupancy"], id: \.self) { f in
                        Button { toast.show("Filters by \(f.lowercased())", icon: "line.3.horizontal.decrease.circle") } label: {
                            Text(f).font(.sauce(size: 13)).foregroundStyle(PDP.text2)
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .overlay(Capsule().strokeBorder(Color(hex: 0xD1D5DB)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 12)
            Rectangle().fill(PDP.border).frame(height: 1)
            HStack(spacing: 6) {
                ForEach([("All", 14), ("Ensuite", 6), ("Studio", 8)], id: \.0) { t in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { tab = t.0 } } label: {
                        Text("\(t.0) (\(t.1))")
                            .font(.sauce(size: 15, weight: tab == t.0 ? .semibold : .regular))
                            .foregroundStyle(tab == t.0 ? Theme.brand : PDP.text2)
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(tab == t.0 ? Theme.brandTint : .clear,
                                        in: UnevenRoundedRectangle(topLeadingRadius: 10, topTrailingRadius: 10, style: .continuous))
                            .overlay {
                                if tab == t.0 {
                                    UnevenRoundedRectangle(topLeadingRadius: 10, topTrailingRadius: 10, style: .continuous)
                                        .strokeBorder(Theme.brand.opacity(0.6))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(PDP.border).frame(height: 1) }

            VStack(spacing: 10) {
                ForEach(groups, id: \.kind) { g in
                    ForEach(g.rooms) { r in RoomCard(room: r, book: book) }
                    SoldOutCard(count: g.kind == "Ensuite" ? 4 : 5)
                }
            }
            .padding(10)
            .background(LinearGradient(colors: [Color(hex: 0xFFFAF3), Color(hex: 0xCBCFD4)], startPoint: .top, endPoint: .bottom))
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .pdpCard()
    }

    var groups: [(kind: String, rooms: [RoomType])] {
        ["Ensuite", "Studio"]
            .filter { tab == "All" || tab == $0 }
            .map { k in (k, RoomType.vega.filter { $0.kind == k }) }
    }
}

struct RoomCard: View {
    @Environment(ToastCenter.self) var toast
    let room: RoomType
    let book: (RoomType) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text(room.name).font(.sauce(size: 18, weight: .semibold)).foregroundStyle(PDP.text)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(room.images.indices, id: \.self) { i in
                            Color.clear.frame(width: 240, height: 140)
                                .overlay { Image(room.images[i]).resizable().scaledToFill() }
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(alignment: .bottomLeading) {
                                    if i == 0 {
                                        Label("\(room.images.count + 4)", systemImage: "photo")
                                            .font(.sauce(size: 12, weight: .medium)).foregroundStyle(.white)
                                            .padding(.horizontal, 6).padding(.vertical, 3)
                                            .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 4))
                                            .padding(8)
                                    }
                                }
                        }
                    }
                }
                HStack(spacing: 6) {
                    if let from = room.availableFrom {
                        (Text("Available from : ") + Text(from).bold())
                            .font(.sauce(size: 12)).foregroundStyle(PDP.green)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(PDP.greenSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(PDP.green.opacity(0.5)))
                    } else {
                        SoldOutChip()
                    }
                    Text("·").foregroundStyle(PDP.sub)
                    (Text("From: ").foregroundStyle(PDP.sub) + Text("£\(room.weekly)/week").bold().foregroundStyle(PDP.text))
                        .font(.sauce(size: 12))
                }
                LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], spacing: 10) {
                    ForEach(room.features, id: \.self) { f in
                        HStack(spacing: 8) {
                            Image(systemName: f.icon).font(.system(size: 15)).foregroundStyle(PDP.text2).frame(width: 20)
                            Text(f.label).font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                        }
                    }
                }
                Button { toast.show("Opens the room's full details", icon: "info.circle.fill") } label: {
                    HStack(spacing: 4) {
                        Text("View More Details")
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                    }
                    .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(Theme.brand)
                }
            }
            .padding(16)

            Rectangle().fill(PDP.border).frame(height: 1)

            if room.soldOut {
                HStack {
                    Text("Looking for different dates?").font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                    Spacer()
                    OutlineSmallButton(title: "Join Waitlist") { toast.show("You'd join the waitlist for this room", icon: "bell.fill") }
                }
                .padding(16)
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.clock").font(.system(size: 22)).foregroundStyle(Theme.brand)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Apply for Fall 2027").font(.sauce(size: 15, weight: .semibold)).foregroundStyle(PDP.text)
                        Text("Save your spot early").font(.sauce(size: 12)).foregroundStyle(PDP.sub)
                    }
                    Spacer()
                    OutlineSmallButton(title: "Apply Now") { toast.show("Applying for next year opens its own flow", icon: "info.circle.fill") }
                }
                .padding(16)
                .background(LinearGradient(colors: [.white, PDP.pinkSoft], startPoint: .leading, endPoint: .trailing))

                Rectangle().fill(PDP.border).frame(height: 1)

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 5) {
                        KeyValue(key: "Duration", value: "\(room.weeks) weeks")
                        KeyValue(key: "Available From", value: room.availableFrom ?? "")
                        KeyValue(key: "Move Out", value: room.moveOut.replacingOccurrences(of: " 20", with: ", 20"))
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 8) {
                        HStack(spacing: 4) {
                            Text("£\(room.weekly)/week").font(.sauce(size: 18, weight: .bold)).foregroundStyle(PDP.text)
                            Image(systemName: "info.circle").font(.system(size: 13)).foregroundStyle(PDP.sub)
                        }
                        Button { Haptics.tap(); book(room) } label: {
                            Text("Book").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(.white)
                                .frame(width: 140, height: 42)
                                .background(PDP.brandGradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(16)
            }
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(PDP.border))
    }
}

struct SoldOutCard: View {
    @Environment(ToastCenter.self) var toast
    let count: Int
    var body: some View {
        HStack {
            SoldOutChip()
            Spacer()
            Button { toast.show("Shows \(count) sold-out rooms", icon: "info.circle.fill") } label: {
                HStack(spacing: 4) {
                    Text("View Sold Out Rooms (\(count))")
                    Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold))
                }
                .font(.sauce(size: 14, weight: .medium)).foregroundStyle(Theme.brand)
            }
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(PDP.border))
    }
}

// MARK: - House rules

struct PDPHouseRules: View {
    let rules: [(icon: String, title: String, items: [(String?, String)])] = [
        ("list.clipboard", "Cancellation Policies", [
            ("No Place No Pay", "After cooling-off period has expired: if the 48-hour cooling-off period has expired there are some scenarios where you may be able to cancel your booking if you meet the necessary requirements. If your offer of a place at your preferred University is withdrawn because you didn't achieve the required grades, you may be eligible to be released from your tenancy."),
            ("No Visa No Pay", "If you cannot get a visa to study at a UK University (either on campus or online remote study) and you can provide written evidence that your visa and university application has been refused, they will release you from your tenancy agreement and make a full refund."),
        ]),
        ("checkmark.seal", "Room allocation", [(nil, "Students can indicate specific room number or location preferences during the booking process, and the Amber team will accommodate these preferences wherever possible, based on availability.")]),
        ("calendar.badge.checkmark", "Check in guide", [(nil, "Approximately 2–4 weeks prior to the scheduled move-in date, students will receive check-in instructions via email. This includes the steps to select a check-in date and time slot, complete necessary documentation, and settle any outstanding payments prior to arrival.")]),
        ("checkmark.seal", "Renewal policy", [(nil, "Students who wish to extend their stay can contact the Amber team for renewal or rebooking at the same accommodation. Our team will support the renewal process and help students secure a suitable room of their choice.")]),
        ("checkmark.seal", "Early check in policy", [(nil, "Early check-in requests can be shared in advance with the Amber team. Our team will do a feasibility check to facilitate early check-in requests based on room readiness and availability. Additional charges may apply where applicable.")]),
    ]

    var body: some View {
        SectionCard(title: "House Rules", contentPadding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rules.indices, id: \.self) { i in
                    let r = rules[i]
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: r.icon).font(.system(size: 17)).foregroundStyle(Color(hex: 0x1E3A8A)).frame(width: 24)
                        VStack(alignment: .leading, spacing: 12) {
                            Text(r.title).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(PDP.text)
                            ForEach(r.items.indices, id: \.self) { j in
                                ExpandableText(title: r.items[j].0, text: r.items[j].1)
                            }
                        }
                    }
                    .padding(16)
                    .overlay(alignment: .bottom) {
                        if i < rules.count - 1 { Rectangle().fill(PDP.border).frame(height: 1).padding(.horizontal, 16) }
                    }
                }
            }
        }
    }
}

struct ExpandableText: View {
    let title: String?
    let text: String
    @State var open = false
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title { Text(title).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(PDP.text2) }
            Text(text).font(.sauce(size: 13)).foregroundStyle(PDP.sub)
                .lineLimit(open ? nil : 1)
            Button { withAnimation(.easeInOut(duration: 0.2)) { open.toggle() } } label: {
                HStack(spacing: 4) {
                    Text(open ? "View less" : "View more")
                    Image(systemName: open ? "chevron.up" : "chevron.right").font(.system(size: 11, weight: .semibold))
                }
                .font(.sauce(size: 13, weight: .medium)).foregroundStyle(PDP.text)
            }
            .padding(.top, 2)
        }
    }
}

// MARK: - Payment and fees

struct PDPPaymentFees: View {
    var body: some View {
        SectionCard(title: "Payment and Fees") {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.seal").font(.system(size: 17)).foregroundStyle(Color(hex: 0x1E3A8A)).frame(width: 24)
                    ExpandableText(title: "Guarantor Requirement",
                                   text: "Parent or legal Guardian resident in the UK must stand as Guarantor. The Guarantor is legally bound to pay any debts accrued during the tenancy if the tenant refuses to pay. Students who can't provide a UK Guarantor pay their rent in advance in August, October, December and February.")
                }
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "creditcard").font(.system(size: 17)).foregroundStyle(Color(hex: 0x1E3A8A)).frame(width: 24)
                    VStack(alignment: .leading, spacing: 8) {
                        ExpandableText(title: "Mode Of Payment",
                                       text: "They accept payment by Mastercard and Visa debit and credit card, and Western Union. All amounts due must be paid in UK Sterling. Interest will be charged on late or overdue payments at 3% above the Bank of England base rate.")
                        HStack(spacing: 6) {
                            ForEach(["PayPal", "VISA", "AMEX"], id: \.self) { m in
                                Text(m).font(.sauce(size: 11, weight: .bold)).foregroundStyle(Color(hex: 0x1E3A8A))
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(PDP.border))
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Neighbourhood

struct PDPNeighbourhood: View {
    @Environment(ToastCenter.self) var toast
    @State var tab = "Cost of Living"
    var body: some View {
        SectionCard(title: "Neighbourhood") {
            VStack(alignment: .leading, spacing: 14) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["Cost of Living", "Getting Around", "Community", "Climate"], id: \.self) { t in
                            Button {
                                if t == "Cost of Living" { tab = t } else { toast.show("\(t) fills in from live data", icon: "info.circle.fill") }
                            } label: {
                                Text(t).font(.sauce(size: 13, weight: tab == t ? .semibold : .regular))
                                    .foregroundStyle(tab == t ? .white : PDP.text2)
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(tab == t ? PDP.text : .white, in: Capsule())
                                    .overlay(Capsule().strokeBorder(tab == t ? .clear : Color(hex: 0xD1D5DB)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("LIVING COST").font(.sauce(size: 11, weight: .semibold)).tracking(1).foregroundStyle(PDP.sub)
                    Text("51% higher").font(.sauce(size: 26, weight: .bold)).foregroundStyle(Color(hex: 0xD97706))
                    Text("Compared to top cities average").font(.sauce(size: 13)).foregroundStyle(PDP.sub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color(hex: 0xFFF7ED), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 10) {
                    TrendRow(up: true, text: "Rent is 51% higher than the top cities average")
                    TrendRow(up: false, text: "Transit costs are 27% lower than the top cities average")
                    TrendRow(up: true, text: "Grocery prices are 11% higher than the top cities average")
                }
                Text("Source : Numbeo cost-of-living datasets").font(.sauce(size: 11)).foregroundStyle(PDP.sub)
            }
        }
    }
}

struct TrendRow: View {
    let up: Bool
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: up ? "arrow.up.right" : "arrow.down.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(up ? Color(hex: 0xDC2626) : PDP.green)
                .frame(width: 22, height: 22)
                .background((up ? Color(hex: 0xFEE2E2) : PDP.greenSoft), in: Circle())
            Text(text).font(.sauce(size: 14)).foregroundStyle(PDP.text2)
        }
    }
}

// MARK: - Meet the residents

struct PDPResidents: View {
    let rows: [(String, Int)] = [("London Metropolitan University", 29), ("University of Greenwich (Medway Campus)", 29),
                                 ("Chelsea College of Arts", 14), ("Others", 28)]
    var body: some View {
        SectionCard(title: "Meet the Residents") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    TagChip(text: "Multicultural Student Community", icon: "globe", tint: PDP.text2, fill: Theme.soft)
                }
                HStack(spacing: 6) {
                    Text("🇮🇳")
                    Text("Preferred by Indian Students").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(PDP.text)
                }
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(rows, id: \.0) { r in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(r.0).font(.sauce(size: 13)).foregroundStyle(PDP.text2)
                                Spacer()
                                Text("\(r.1)%").font(.sauce(size: 13, weight: .semibold)).foregroundStyle(PDP.text)
                            }
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Theme.soft)
                                    Capsule().fill(Theme.brand.opacity(0.85)).frame(width: g.size.width * CGFloat(r.1) / 100)
                                }
                            }
                            .frame(height: 6)
                        }
                    }
                }
                Text("Data Source: As per historical booking data").font(.sauce(size: 11)).foregroundStyle(PDP.sub)
            }
        }
    }
}

// MARK: - Map

struct PDPMap: View {
    @Environment(ToastCenter.self) var toast
    let vega = CLLocationCoordinate2D(latitude: 51.4834, longitude: -0.1237)
    let unis: [(String, String)] = [("Chelsea College of Arts", "0.8 mi"),
                                    ("University of Wales Trinity Saint David (London Campus)", "0.8 mi"),
                                    ("City and Guilds of London Art School", "1.0 mi"),
                                    ("University of Arts", "1.5 mi"),
                                    ("London South Bank University", "1.7 mi")]
    var body: some View {
        SectionCard(title: "Nearby Locations and Map") {
            VStack(alignment: .leading, spacing: 14) {
                Map(initialPosition: .region(MKCoordinateRegion(center: vega,
                                                                span: MKCoordinateSpan(latitudeDelta: 0.025, longitudeDelta: 0.025)))) {
                    Marker("\(Prototype.property), London", systemImage: "house.fill", coordinate: vega).tint(Theme.brand)
                }
                .frame(height: 190)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .allowsHitTesting(false)
                .overlay(alignment: .bottomTrailing) {
                    Button { toast.show("Opens the full map", icon: "map.fill") } label: {
                        Text("Explore").font(.sauce(size: 13, weight: .semibold)).foregroundStyle(PDP.text)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(.white, in: Capsule())
                            .shadow(color: .black.opacity(0.15), radius: 4, y: 1)
                    }
                    .padding(10)
                }
                Label("Universities", systemImage: "graduationcap.fill")
                    .font(.sauce(size: 15, weight: .semibold)).foregroundStyle(PDP.text)
                VStack(spacing: 0) {
                    ForEach(unis, id: \.0) { u in
                        HStack(alignment: .top) {
                            Text(u.0).font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                            Spacer(minLength: 12)
                            Text(u.1).font(.sauce(size: 13, weight: .medium)).foregroundStyle(PDP.sub)
                        }
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) { Rectangle().fill(PDP.border).frame(height: 1) }
                    }
                }
                MoreButton(title: "View More Nearby Places", open: false) { toast.show("Shows more nearby places", icon: "mappin.and.ellipse") }
            }
        }
    }
}

// MARK: - Reviews

struct PDPReviews: View {
    @Environment(ToastCenter.self) var toast
    var body: some View {
        SectionCard(title: "Reviews") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Text("5.0").font(.sauce(size: 34, weight: .bold)).foregroundStyle(PDP.text)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 2) {
                            ForEach(0..<5, id: \.self) { _ in Image(systemName: "star.fill").font(.system(size: 12)).foregroundStyle(PDP.star) }
                        }
                        Text("1 Review").font(.sauce(size: 13)).foregroundStyle(PDP.sub)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Text("SR").font(.sauce(size: 13, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 34, height: 34).background(Color(hex: 0x6366F1), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Student resident").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(PDP.text)
                            HStack(spacing: 3) {
                                Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(PDP.star)
                                Text("5.0").font(.sauce(size: 12, weight: .medium)).foregroundStyle(PDP.text2)
                            }
                        }
                    }
                    Text("Great place").font(.sauce(size: 14)).foregroundStyle(PDP.text2)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                OutlineWideButton(title: "Read All Reviews") { toast.show("Opens all reviews", icon: "star.fill") }
            }
        }
    }
}

// MARK: - Price trend

struct PDPPriceTrend: View {
    let viewRooms: () -> Void
    var body: some View {
        SectionCard(title: "Price Trend") {
            VStack(alignment: .leading, spacing: 12) {
                TrendCard(tint: PDP.green, fill: PDP.greenSoft, icon: "banknote", title: "Big Savings", value: "£471.87",
                          text: "Save up to £471.87 when you reserve this property for long term.")
                VStack(alignment: .leading, spacing: 8) {
                    TrendCard(tint: Color(hex: 0xD97706), fill: Color(hex: 0xFFF7ED), icon: "chart.line.uptrend.xyaxis",
                              title: "Projected Price", value: "+1.95%",
                              text: "Price of this property is expected to increase by 1.95% in January, 2027.")
                    Button(action: viewRooms) {
                        HStack(spacing: 4) {
                            Text("Book now")
                            Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                        }
                        .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(Theme.brand)
                    }
                    .padding(.leading, 4)
                }
                TrendCard(tint: PDP.text2, fill: Theme.soft, icon: "clock.arrow.circlepath", title: "Last 12 months", value: "+1.95%",
                          text: "This property price has gone up by 1.95% in the past 12 months.")
                (Text("Average cost in London: ").foregroundStyle(PDP.sub) + Text("£424.66/week").bold().foregroundStyle(PDP.text))
                    .font(.sauce(size: 13))
            }
        }
    }
}

struct TrendCard: View {
    let tint: Color
    let fill: Color
    let icon: String
    let title: String
    let value: String
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(tint)
                .frame(width: 34, height: 34).background(.white, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(PDP.text)
                    Spacer()
                    Text(value).font(.sauce(size: 16, weight: .bold)).foregroundStyle(tint)
                }
                Text(text).font(.sauce(size: 13)).foregroundStyle(PDP.text2)
            }
        }
        .padding(12)
        .background(fill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Sticky bottom bar

struct PDPBottomBar: View {
    @Environment(ToastCenter.self) var toast
    let viewRooms: () -> Void
    let enquire: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: -3) {
                    Text("amber").font(.sauce(size: 10, weight: .semibold))
                    Text("student housing fest").font(.sauce(size: 15, weight: .heavy))
                }
                .foregroundStyle(Color(hex: 0x3B2A0A))
                .padding(.horizontal, 12)
                .frame(maxHeight: .infinity)
                .background(LinearGradient(colors: [Color(hex: 0xF5C76B), Color(hex: 0xE2A743)], startPoint: .leading, endPoint: .trailing))
                Text("Amber sale for limited period")
                    .font(.sauce(size: 13, weight: .semibold)).foregroundStyle(Color(hex: 0x3B2A0A))
                    .frame(maxWidth: .infinity)
            }
            .frame(height: 38)
            .background(Color(hex: 0xFDEBD3))

            HStack(spacing: 10) {
                Button { toast.show("Calls or chats with an Amber expert", icon: "headphones") } label: {
                    Image(systemName: "headphones").font(.system(size: 20, weight: .medium)).foregroundStyle(PDP.text)
                        .frame(width: 54, height: 50)
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color(hex: 0xD1D5DB)))
                }
                .buttonStyle(PressStyle())
                Button { Haptics.tap(); viewRooms() } label: {
                    Text("View Rooms").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(PDP.brandGradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressStyle())
                Button { Haptics.tap(); enquire() } label: {
                    Text("Enquire Now").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.brand)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.brand, lineWidth: 1.5))
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .background(Color.white.ignoresSafeArea(edges: .bottom))
        }
        .overlay(alignment: .top) { Rectangle().fill(PDP.border).frame(height: 1) }
    }
}

// MARK: - Small pieces

extension View {
    /// White card with the website's SectionContainer edge and shadow.
    func pdpCard(radius: CGFloat = 16) -> some View {
        self
            .background(.white, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(PDP.cardEdge))
            .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
            .padding(.horizontal, 8)
    }

    /// Lets the section tabs and View Rooms land a section just below the sticky header.
    /// The section tabs follow it: a section is current while it crosses the line under the sticky header.
    func pdpAnchor(_ id: String, current: Binding<String>, inset: CGFloat = 166) -> some View {
        // An invisible marker sits `inset` points above the section, so scrolling to it leaves the
        // section just under the sticky header. The negative padding keeps the page layout unchanged.
        VStack(spacing: 0) {
            Color.clear.frame(height: inset).id(id)
            self
                .onGeometryChange(for: Bool.self) { g in
                    let f = g.frame(in: .named("pdp"))
                    return f.minY < 180 && f.maxY > 180
                } action: { isCurrent in
                    if isCurrent { current.wrappedValue = id }
                }
        }
        .padding(.top, -inset)
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    var contentPadding: CGFloat = 16
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.sauce(size: 16, weight: .bold)).foregroundStyle(PDP.text)
                .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 12)
            Rectangle().fill(PDP.border).frame(height: 1)
            content().padding(contentPadding)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pdpCard()
    }
}

struct MoreButton: View {
    let title: String
    let open: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 12, weight: .semibold))
            }
            .font(.sauce(size: 15, weight: .medium)).foregroundStyle(Theme.brand)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
    }
}

struct OutlineSmallButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.brand)
                .padding(.horizontal, 16).frame(height: 40)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.brand, lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
    }
}

struct OutlineWideButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.brand)
                .frame(maxWidth: .infinity).frame(height: 46)
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.brand, lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
    }
}

struct SoldOutChip: View {
    var body: some View {
        Text("SOLD OUT").font(.sauce(size: 11, weight: .semibold)).tracking(0.5).foregroundStyle(PDP.sub)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color(hex: 0x9CA3AF)))
    }
}

struct KeyValue: View {
    let key: String
    let value: String
    var body: some View {
        (Text("\(key): ").foregroundStyle(PDP.sub) + Text(value).bold().foregroundStyle(PDP.text))
            .font(.sauce(size: 12))
    }
}

struct TagChip: View {
    let text: String
    let icon: String
    let tint: Color
    let fill: Color
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11, weight: .semibold))
            Text(text).font(.sauce(size: 12, weight: .medium))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(fill, in: Capsule())
        .overlay(Capsule().strokeBorder(fill == .white ? Color(hex: 0xD1D5DB) : .clear))
    }
}

struct FactTile: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11))
            Text(text).font(.sauce(size: 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.85)
        }
        .foregroundStyle(PDP.text2)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Theme.soft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct DashedLine: View {
    var body: some View {
        Line().stroke(Color(hex: 0xD1D5DB), style: StrokeStyle(lineWidth: 1, dash: [5, 4])).frame(height: 1)
    }
    struct Line: Shape {
        func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: 0, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX, y: r.midY)) } }
    }
}

struct WhiteCircle: View {
    let icon: String
    var tint: Color = PDP.text
    let action: () -> Void
    var body: some View {
        Button(action: action) { WhiteCircleLabel(icon: icon, tint: tint) }
            .buttonStyle(PressStyle())
    }
}

struct WhiteCircleLabel: View {
    let icon: String
    var tint: Color = PDP.text
    var body: some View {
        Image(systemName: icon).font(.system(size: 15, weight: .medium)).foregroundStyle(tint)
            .frame(width: 38, height: 38)
            .background(.white, in: Circle())
            .overlay(Circle().strokeBorder(PDP.border))
            .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
    }
}

struct PlainIcon: View {
    let icon: String
    var tint: Color = PDP.text
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 17, weight: .medium)).foregroundStyle(tint)
                .frame(width: 36, height: 36).contentShape(Rectangle())
        }
    }
}

/// Launch-argument shortcuts for testing and screenshots; they fire only on the first appearance.
enum LaunchShortcuts { nonisolated(unsafe) static var used = false }
