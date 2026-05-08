/// Optional white-label branding applied to all PDF report requests.
///
/// Set this once on ``AstrologyAPIConfiguration`` and it will automatically
/// be merged into every PDF endpoint call.
public struct PDFBranding: Codable, Sendable {
    /// URL of your company logo (e.g. `"https://example.com/logo.png"`).
    public var logoUrl: String?
    /// Your company or app name.
    public var companyName: String?
    /// Short company description or tagline.
    public var companyInfo: String?
    /// Your website URL.
    public var domainUrl: String?
    /// Support or contact email.
    public var companyEmail: String?
    /// Company landline number.
    public var companyLandline: String?
    /// Company mobile number.
    public var companyMobile: String?
    /// Footer hyperlink text or URL.
    public var footerLink: String?
    /// Chart drawing style. Accepted values: `"north-indian"`, `"south-indian"`, `"east-indian"`.
    public var chartStyle: String?

    public init(
        logoUrl: String? = nil,
        companyName: String? = nil,
        companyInfo: String? = nil,
        domainUrl: String? = nil,
        companyEmail: String? = nil,
        companyLandline: String? = nil,
        companyMobile: String? = nil,
        footerLink: String? = nil,
        chartStyle: String? = nil
    ) {
        self.logoUrl = logoUrl
        self.companyName = companyName
        self.companyInfo = companyInfo
        self.domainUrl = domainUrl
        self.companyEmail = companyEmail
        self.companyLandline = companyLandline
        self.companyMobile = companyMobile
        self.footerLink = footerLink
        self.chartStyle = chartStyle
    }

    private enum CodingKeys: String, CodingKey {
        case logoUrl = "logo_url"
        case companyName = "company_name"
        case companyInfo = "company_info"
        case domainUrl = "domain_url"
        case companyEmail = "company_email"
        case companyLandline = "company_landline"
        case companyMobile = "company_mobile"
        case footerLink = "footer_link"
        case chartStyle = "chart_style"
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(logoUrl, forKey: .logoUrl)
        try c.encodeIfPresent(companyName, forKey: .companyName)
        try c.encodeIfPresent(companyInfo, forKey: .companyInfo)
        try c.encodeIfPresent(domainUrl, forKey: .domainUrl)
        try c.encodeIfPresent(companyEmail, forKey: .companyEmail)
        try c.encodeIfPresent(companyLandline, forKey: .companyLandline)
        try c.encodeIfPresent(companyMobile, forKey: .companyMobile)
        try c.encodeIfPresent(footerLink, forKey: .footerLink)
        try c.encodeIfPresent(chartStyle, forKey: .chartStyle)
    }

    /// Returns a flat `[String: String]` dictionary for merging into request bodies.
    internal func asDictionary() -> [String: String] {
        var d: [String: String] = [:]
        if let v = logoUrl        { d["logo_url"] = v }
        if let v = companyName    { d["company_name"] = v }
        if let v = companyInfo    { d["company_info"] = v }
        if let v = domainUrl      { d["domain_url"] = v }
        if let v = companyEmail   { d["company_email"] = v }
        if let v = companyLandline { d["company_landline"] = v }
        if let v = companyMobile  { d["company_mobile"] = v }
        if let v = footerLink     { d["footer_link"] = v }
        if let v = chartStyle     { d["chart_style"] = v }
        return d
    }
}
