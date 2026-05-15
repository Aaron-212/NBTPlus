import SwiftUI

struct NBTHexInspectorView: View {
    let data: Data?

    var body: some View {
        if let data {
            GeometryReader { proxy in
                let bytesPerRow = Self.bytesPerRow(for: proxy.size.width)
                HexDump(data: data, bytesPerRow: bytesPerRow)
            }
        } else {
            ContentUnavailableView("Error encoding NBT to binary", image: "exclamationmark.octagon.fill")
        }
    }

    private static func bytesPerRow(for width: CGFloat) -> Int {
        let approxCharWidth: CGFloat = 8
        let neededFor16 = CGFloat(75) * approxCharWidth
        return width >= neededFor16 ? 16 : 8
    }
}

// MARK: - Dump body

private struct HexDump: View {
    let data: Data
    let bytesPerRow: Int

    var body: some View {
        let rowCount = (data.count + bytesPerRow - 1) / bytesPerRow

        ScrollView(.vertical) {
            LazyVStack(alignment: .leading, spacing: 2) {
                ForEach(0..<rowCount, id: \.self) { row in
                    HexRow(
                        data: data,
                        rowIndex: row,
                        bytesPerRow: bytesPerRow
                    )
                    .font(.system(size: 11, design: .monospaced))
                }
            }
            .padding()
        }
    }
}

// MARK: - A single row

private struct HexRow: View {
    let data: Data
    let rowIndex: Int
    let bytesPerRow: Int

    var body: some View {
        let start = rowIndex * bytesPerRow
        let end = min(start + bytesPerRow, data.count)
        let slice = data[start..<end]

        HStack(spacing: 12) {
            Text(Self.offsetString(start))
                .foregroundStyle(.secondary)

            Text(Self.hexString(for: slice, bytesPerRow: bytesPerRow))
                .foregroundStyle(.primary)

            Text(Self.asciiString(for: slice))
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .fixedSize(horizontal: true, vertical: false)
    }

    // MARK: Formatting helpers

    private static func offsetString(_ offset: Int) -> String {
        String(format: "0x%04X", offset)
    }

    /// Produces "XX XX XX XX  XX XX XX XX" with a double-space in the middle
    /// for 16-byte rows (classic hexdump look), and pads with spaces so that
    /// the final short row still aligns with full rows above it.
    private static func hexString(for slice: Data, bytesPerRow: Int) -> String {
        var out = ""
        out.reserveCapacity(bytesPerRow * 3 + 1)

        let half = bytesPerRow / 2
        for i in 0..<bytesPerRow {
            if i < slice.count {
                let byte = slice[slice.startIndex + i]
                out.append(Self.hexByte(byte))
            } else {
                out.append("  ")  // two spaces where a byte would be
            }
            // Space between bytes, extra space at the half-row boundary.
            if i == half - 1 && bytesPerRow == 16 {
                out.append("  ")
            } else if i < bytesPerRow - 1 {
                out.append(" ")
            }
        }
        return out
    }

    private static func asciiString(for slice: Data) -> String {
        var out = ""
        out.reserveCapacity(slice.count)
        for byte in slice {
            // Printable ASCII is 0x20...0x7E.
            if (0x20...0x7E).contains(byte) {
                out.append(Character(UnicodeScalar(byte)))
            } else {
                out.append(".")
            }
        }
        return out
    }

    /// Fast two-digit uppercase hex without going through String(format:).
    private static func hexByte(_ byte: UInt8) -> String {
        let table: [Character] = [
            "0", "1", "2", "3", "4", "5", "6", "7",
            "8", "9", "A", "B", "C", "D", "E", "F",
        ]
        return String([table[Int(byte >> 4)], table[Int(byte & 0x0F)]])
    }
}
