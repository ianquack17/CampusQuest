import Foundation

struct District: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let discoveryIDs: Set<Discovery.ID>

    static let allDistricts: [District] = [
        District(
            id: "harbor-district",
            name: "Harbor District",
            description: "Student life, food, and campus crossroads centered around Kirkhof.",
            discoveryIDs: Set([
                UUID(uuidString: "67A762B7-B176-4A19-A0B3-A25EE082E7E2")!,
                UUID(uuidString: "75982EA8-02CB-4734-8D9D-1D1695108EF7")!,
                UUID(uuidString: "7D5976AD-FA16-4132-9F47-089667B3C958")!,
                UUID(uuidString: "F5B6BE12-47CB-4C53-B762-B3D97698B37B")!,
                UUID(uuidString: "65082BE4-9DA6-4688-A306-29BDCB8716BC")!,
                UUID(uuidString: "463E247E-E11F-4143-AB62-379C089DA92E")!
            ])
        ),
        District(
            id: "library-district",
            name: "Library District",
            description: "Study routes, quiet corners, and knowledge landmarks.",
            discoveryIDs: Set([
                UUID(uuidString: "6D980F67-971F-477A-921A-716B2A8F6501")!,
                UUID(uuidString: "F2D32D8D-1EA5-45E2-9BF2-139F68C23672")!,
                UUID(uuidString: "D15B7ED9-A7F9-46DD-A48D-C43AA34EBCF1")!,
                UUID(uuidString: "F5E741EF-935D-4FB0-A08C-57632C9F7502")!
            ])
        ),
        District(
            id: "athletics-district",
            name: "Athletics District",
            description: "Fields, courts, and high-energy Laker routes.",
            discoveryIDs: Set([
                UUID(uuidString: "99866B15-017D-4C65-86F3-4D8E4CCCF412")!,
                UUID(uuidString: "34E92D6C-05F0-4B23-B98E-BA6E21697FC3")!,
                UUID(uuidString: "45F1503A-F9D3-417D-BA44-CE0766F541F3")!,
                UUID(uuidString: "52134317-BF59-4C93-B840-5167967D2A83")!
            ])
        ),
        District(
            id: "academic-district",
            name: "Academic District",
            description: "Classroom paths, arts spaces, and campus history.",
            discoveryIDs: Set([
                UUID(uuidString: "5C4BE893-996D-4376-900E-2C6726ED7871")!,
                UUID(uuidString: "D9B32E99-55D1-480A-8195-026832B628D4")!,
                UUID(uuidString: "8AB89C1F-BA53-48EB-9E58-40D508463B58")!,
                UUID(uuidString: "A693CB71-A41C-4E31-8DA2-9F19CD13105D")!,
                UUID(uuidString: "1ECF6D0D-419D-4F07-A1E8-75069EA085FE")!
            ])
        ),
        District(
            id: "arboretum-district",
            name: "Arboretum District",
            description: "Green routes, secrets, and the quieter edge of campus.",
            discoveryIDs: Set([
                UUID(uuidString: "19E6BC62-B551-476A-A683-A938E3032631")!,
                UUID(uuidString: "6EEA8D9C-CB4B-4DF9-8BC3-AD4987852D9B")!
            ])
        )
    ]
}
