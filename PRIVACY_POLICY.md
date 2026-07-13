# Privacy Policy for PXL Print

**Last Updated: July 13, 2026**

## Introduction

PXL Print ("the Application") is a silent browser-based print client for Windows developed by Talentfort ("we", "us", or "our"). This Privacy Policy explains how the Application handles your data.

## Summary

**PXL Print does not collect, store, transmit, or share any personal data.** The Application operates entirely on your local device and does not communicate with any external servers.

## Data Collection

PXL Print does **not** collect any of the following:

- Personal information (name, email, address, etc.)
- Usage analytics or telemetry
- Device identifiers or hardware information
- Browsing history or web activity
- Print job content or history
- Location data
- Cookies or tracking data

## How the Application Works

PXL Print runs as a local background service on your Windows computer. It operates as follows:

1. **Local WebSocket Server**: The Application runs a WebSocket server that listens **only on your local machine** (127.0.0.1). It does not accept connections from external networks or the internet.

2. **Printer Access**: The Application accesses printers installed on your computer through the Windows printing system to send print jobs. It does not log, store, or transmit the content of any print jobs.

3. **TLS Certificates**: The Application generates a self-signed TLS certificate stored locally on your device to encrypt communication between your web browser and the Application. This certificate is used solely for local secure communication and is never transmitted externally.

4. **Configuration**: Application settings (such as server port and allowed origins) are stored locally in a configuration file on your device. These settings are never transmitted to any external service.

## Network Activity

PXL Print communicates **only within your local machine** (localhost/127.0.0.1). The Application does not:

- Make any outbound internet connections
- Send data to any remote servers
- Connect to any cloud services
- Transmit any information outside your device

## Data Storage

The only data stored by PXL Print is:

- **Configuration file**: Application settings stored in your local AppData directory
- **TLS certificate**: A locally generated certificate for secure local communication
- **Application logs**: Diagnostic logs stored locally on your device, containing no personal or print content data

All stored data remains entirely on your device and is never transmitted externally.

## Third-Party Services

PXL Print does **not** integrate with or use any third-party services, analytics platforms, advertising networks, or cloud services.

## Browser SDK

PXL Print provides an optional JavaScript/TypeScript SDK for web developers to integrate printing capabilities into their web applications. The SDK communicates exclusively with the locally installed PXL Print service and does not send any data to external servers.

## Children's Privacy

PXL Print does not collect any personal information from anyone, including children under the age of 13.

## Data Security

Since PXL Print does not collect or transmit any personal data, there is minimal data security risk. The Application uses TLS encryption for local WebSocket communication to ensure that print data transmitted between your browser and the Application remains secure within your device.

## Changes to This Privacy Policy

We may update this Privacy Policy from time to time. Any changes will be reflected by updating the "Last Updated" date at the top of this document. We encourage you to review this Privacy Policy periodically.

## Your Rights

Since PXL Print does not collect any personal data, there is no personal data to access, modify, or delete. You can uninstall the Application at any time through the Windows Settings or Control Panel, which will remove all Application data from your device.

## Open Source

PXL Print is open source software licensed under the MIT License. You can review the complete source code to verify our privacy practices.

## Contact Us

If you have any questions or concerns about this Privacy Policy or the Application, please contact us:

- **Developer**: Talentfort
- **Email**: [your-email@example.com]
- **GitHub**: [your-github-url]

---

*This privacy policy applies to PXL Print version 1.0 and later.*
