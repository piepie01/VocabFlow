import UIKit
import SwiftUI
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    private var hostingController: UIHostingController<ShareView>?

    override func viewDidLoad() {
        super.viewDidLoad()
        loadInputText { [weak self] text in
            guard let self else { return }
            let viewModel = ShareViewModel(inputText: text, extensionContext: self.extensionContext)
            let view = ShareView(viewModel: viewModel)
            let hosting = UIHostingController(rootView: view)
            self.addChild(hosting)
            hosting.view.translatesAutoresizingMaskIntoConstraints = false
            self.view.addSubview(hosting.view)
            NSLayoutConstraint.activate([
                hosting.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                hosting.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
                hosting.view.topAnchor.constraint(equalTo: self.view.topAnchor),
                hosting.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
            ])
            hosting.didMove(toParent: self)
            self.hostingController = hosting
        }
    }

    private func loadInputText(completion: @escaping (String) -> Void) {
        guard let extensionItems = extensionContext?.inputItems as? [NSExtensionItem] else {
            completion("")
            return
        }

        for item in extensionItems {
            guard let attachments = item.attachments else { continue }
            for provider in attachments {
                let type = UTType.plainText.identifier
                if provider.hasItemConformingToTypeIdentifier(type) {
                    provider.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
                        if let text = item as? String {
                            DispatchQueue.main.async { completion(text) }
                        } else if let url = item as? URL,
                                  let data = try? Data(contentsOf: url),
                                  let text = String(data: data, encoding: .utf8) {
                            DispatchQueue.main.async { completion(text) }
                        } else {
                            DispatchQueue.main.async { completion("") }
                        }
                    }
                    return
                }
            }
        }

        completion("")
    }
}
