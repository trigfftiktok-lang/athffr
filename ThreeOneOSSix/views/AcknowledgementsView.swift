import SwiftUI

struct AcknowledgementsView: View {
    @Environment(\.appLanguage) private var language

    private struct Credit: Identifiable {
        let id = UUID()
        let name: String
        let detailKey: String
    }

    private var credits: [Credit] {
        [
            Credit(
                name: "WQ Files / kolbicz",
                detailKey: "ack.wqfiles"
            ),
            Credit(
                name: "Erosion / jailbreak.party",
                detailKey: "ack.erosion"
            ),
            Credit(
                name: "worse_query / forcequitOS",
                detailKey: "ack.worse_query"
            ),
            Credit(
                name: "3105 / YangJiiii",
                detailKey: "ack.3105"
            ),
            Credit(
                name: "GestaltX / huamidev",
                detailKey: "ack.gestaltx"
            ),
            Credit(
                name: "YumEdit / H4CNPE",
                detailKey: "ack.yumedit"
            ),
            Credit(
                name: "Erosion-CN / Kianuni",
                detailKey: "ack.erosion_cn"
            ),
            Credit(
                name: "WQManager / hseons",
                detailKey: "ack.wqmanager"
            ),
            Credit(
                name: "AltGallery / bebound",
                detailKey: "ack.altgallery"
            ),
        ]
    }

    var body: some View {
        List {
            Section {
                Text(language.text("ack.footer"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section(language.text("ack.credits")) {
                ForEach(credits) { credit in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(credit.name)
                            .font(.subheadline.weight(.medium))
                        Text(language.text(credit.detailKey))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }

            Section(language.text("ack.license")) {
                Text("GPL-3.0-or-later")
                    .font(.footnote.monospaced())
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(language.text("ack.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
