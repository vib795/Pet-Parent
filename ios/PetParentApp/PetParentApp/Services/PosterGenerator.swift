import Foundation
import UIKit
import PDFKit
import CoreImage.CIFilterBuiltins

class PosterGenerator {
    static let shared = PosterGenerator()

    private init() {}

    // MARK: - Generate Lost Pet Poster
    func generatePoster(for post: LostPost, template: PosterTemplate = .standard) -> Data? {
        let pageSize = CGSize(width: 612, height: 792) // 8.5" x 11" at 72 DPI

        let pdfMetaData = [
            kCGPDFContextCreator: "PetParent",
            kCGPDFContextAuthor: "PetParent App",
            kCGPDFContextTitle: "Lost Pet Poster - \(post.petName)"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize),
                                             format: format)

        let data = renderer.pdfData { context in
            context.beginPage()
            let cgContext = context.cgContext

            switch template {
            case .standard:
                drawStandardPoster(in: cgContext, pageSize: pageSize, post: post)
            case .premium:
                drawPremiumPoster(in: cgContext, pageSize: pageSize, post: post)
            }
        }

        return data
    }

    // MARK: - Standard Template
    private func drawStandardPoster(in context: CGContext, pageSize: CGSize, post: LostPost) {
        let margin: CGFloat = 40
        var yPosition: CGFloat = margin

        // Title
        let titleText = "LOST PET"
        let titleFont = UIFont.boldSystemFont(ofSize: 48)
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: UIColor.red
        ]
        let titleSize = titleText.size(withAttributes: titleAttributes)
        let titleRect = CGRect(
            x: (pageSize.width - titleSize.width) / 2,
            y: yPosition,
            width: titleSize.width,
            height: titleSize.height
        )
        titleText.draw(in: titleRect, withAttributes: titleAttributes)
        yPosition += titleSize.height + 20

        // Pet Photo
        if let photoData = post.photoData,
           let image = UIImage(data: photoData) {
            let imageSize = CGSize(width: 400, height: 400)
            let imageRect = CGRect(
                x: (pageSize.width - imageSize.width) / 2,
                y: yPosition,
                width: imageSize.width,
                height: imageSize.height
            )
            image.draw(in: imageRect)
            yPosition += imageSize.height + 20
        }

        // Pet Name
        let nameText = post.petName
        let nameFont = UIFont.boldSystemFont(ofSize: 36)
        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: nameFont,
            .foregroundColor: UIColor.black
        ]
        let nameSize = nameText.size(withAttributes: nameAttributes)
        let nameRect = CGRect(
            x: (pageSize.width - nameSize.width) / 2,
            y: yPosition,
            width: nameSize.width,
            height: nameSize.height
        )
        nameText.draw(in: nameRect, withAttributes: nameAttributes)
        yPosition += nameSize.height + 20

        // Details
        let detailFont = UIFont.systemFont(ofSize: 18)
        let detailAttributes: [NSAttributedString.Key: Any] = [
            .font: detailFont,
            .foregroundColor: UIColor.darkGray
        ]

        let details = [
            "Species: \(post.species)",
            post.breed.map { "Breed: \($0)" },
            post.color.map { "Color: \($0)" },
            "Last Seen: \(post.lastSeenLocation.displayName)",
            "Date: \(formatDate(post.lastSeenDate))"
        ].compactMap { $0 }

        for detail in details {
            let detailSize = detail.size(withAttributes: detailAttributes)
            let detailRect = CGRect(
                x: margin,
                y: yPosition,
                width: pageSize.width - (margin * 2),
                height: detailSize.height
            )
            detail.draw(in: detailRect, withAttributes: detailAttributes)
            yPosition += detailSize.height + 10
        }

        yPosition += 20

        // Description
        if !post.description.isEmpty {
            let descText = "Description:\n\(post.description)"
            let descFont = UIFont.systemFont(ofSize: 16)
            let descAttributes: [NSAttributedString.Key: Any] = [
                .font: descFont,
                .foregroundColor: UIColor.black
            ]
            let descRect = CGRect(
                x: margin,
                y: yPosition,
                width: pageSize.width - (margin * 2),
                height: 100
            )
            descText.draw(in: descRect, withAttributes: descAttributes)
            yPosition += 120
        }

        // Contact Info
        let contactTitle = "If Found, Please Contact:"
        let contactTitleFont = UIFont.boldSystemFont(ofSize: 20)
        let contactTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: contactTitleFont,
            .foregroundColor: UIColor.black
        ]
        let contactTitleSize = contactTitle.size(withAttributes: contactTitleAttributes)
        let contactTitleRect = CGRect(
            x: margin,
            y: yPosition,
            width: pageSize.width - (margin * 2),
            height: contactTitleSize.height
        )
        contactTitle.draw(in: contactTitleRect, withAttributes: contactTitleAttributes)
        yPosition += contactTitleSize.height + 10

        let contactFont = UIFont.systemFont(ofSize: 18)
        let contactAttributes: [NSAttributedString.Key: Any] = [
            .font: contactFont,
            .foregroundColor: UIColor.blue
        ]

        if let phone = post.contactPhone {
            let phoneText = "Phone: \(phone)"
            let phoneSize = phoneText.size(withAttributes: contactAttributes)
            let phoneRect = CGRect(
                x: margin,
                y: yPosition,
                width: pageSize.width - (margin * 2),
                height: phoneSize.height
            )
            phoneText.draw(in: phoneRect, withAttributes: contactAttributes)
            yPosition += phoneSize.height + 10
        }

        if let email = post.contactEmail {
            let emailText = "Email: \(email)"
            let emailSize = emailText.size(withAttributes: contactAttributes)
            let emailRect = CGRect(
                x: margin,
                y: yPosition,
                width: pageSize.width - (margin * 2),
                height: emailSize.height
            )
            emailText.draw(in: emailRect, withAttributes: contactAttributes)
            yPosition += emailSize.height + 20
        }

        // QR Code
        if let qrCodeImage = generateQRCode(for: post) {
            let qrSize: CGFloat = 120
            let qrRect = CGRect(
                x: (pageSize.width - qrSize) / 2,
                y: pageSize.height - qrSize - margin,
                width: qrSize,
                height: qrSize
            )
            qrCodeImage.draw(in: qrRect)

            // QR Code label
            let qrLabel = "Scan for more info"
            let qrLabelFont = UIFont.systemFont(ofSize: 12)
            let qrLabelAttributes: [NSAttributedString.Key: Any] = [
                .font: qrLabelFont,
                .foregroundColor: UIColor.gray
            ]
            let qrLabelSize = qrLabel.size(withAttributes: qrLabelAttributes)
            let qrLabelRect = CGRect(
                x: (pageSize.width - qrLabelSize.width) / 2,
                y: pageSize.height - margin + 5,
                width: qrLabelSize.width,
                height: qrLabelSize.height
            )
            qrLabel.draw(in: qrLabelRect, withAttributes: qrLabelAttributes)
        }
    }

    // MARK: - Premium Template
    private func drawPremiumPoster(in context: CGContext, pageSize: CGSize, post: LostPost) {
        // Premium template with better design
        // For now, similar to standard but with decorative elements

        // Draw background pattern
        context.setFillColor(UIColor.systemYellow.withAlphaComponent(0.1).cgColor)
        context.fill(CGRect(origin: .zero, size: pageSize))

        // Draw border
        context.setStrokeColor(UIColor.red.cgColor)
        context.setLineWidth(10)
        context.stroke(CGRect(x: 20, y: 20, width: pageSize.width - 40, height: pageSize.height - 40))

        // Use standard poster content
        drawStandardPoster(in: context, pageSize: pageSize, post: post)
    }

    // MARK: - QR Code Generation
    func generateQRCode(for post: LostPost) -> UIImage? {
        // Generate deep link or web URL
        let urlString = "https://petparent.app/lost/\(post.id.uuidString)"

        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(urlString.utf8)

        if let outputImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            let scaledImage = outputImage.transformed(by: transform)

            if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
                return UIImage(cgImage: cgImage)
            }
        }

        return nil
    }

    // MARK: - Helper Methods
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    enum PosterTemplate {
        case standard
        case premium
    }
}
