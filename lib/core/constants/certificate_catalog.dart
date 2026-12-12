import '../../shared/models/certificate_model.dart';

/// Official IPST Academy Global IT Certifications & Reward Points catalog
/// matching the provided Global IT Certifications chart.
/// Static defaults are structured for easy updates or future Admin sync.
class CertificateCatalog {
  CertificateCatalog._();

  static const String certificateImageAsset =
      'assets/images/cert_ccna.jpg';

  static const List<String> trackDomains = [
    'Networking',
    'Cybersecurity',
    'Cloud Identity',
    'SD-WAN',
    'CloudOps',
    'Automation',
    'Linux',
    'Data Center',
    'AI Infrastructure',
  ];

  static const List<GlobalCertificate> certificates = [
    GlobalCertificate(
      id: 'cert_ms_entra',
      name: 'Identity & Access Administrator (Entra ID)',
      vendorName: 'Microsoft',
      examCode: 'SC-300',
      category: 'Cloud Identity',
      shortDescription:
          'Manage enterprise identities, Zero Trust access policies, and Microsoft Entra ID governance.',
      requiredPoints: 30,
      imageAsset: 'assets/images/cert_ms_sc300.jpg',
      keyTopics: [
        'Microsoft Entra ID Identity Governance',
        'Authentication & Conditional Access Policies',
        'Workload Identities & App Access',
        'Identity Protection & Audit Monitoring',
      ],
    ),
    GlobalCertificate(
      id: 'cert_ms_soc',
      name: 'Security Operations Analyst (SOC)',
      vendorName: 'Microsoft',
      examCode: 'SC-200',
      category: 'Cybersecurity',
      shortDescription:
          'Detect, investigate, and respond to security threats across cloud and hybrid environments.',
      requiredPoints: 30,
      imageAsset: 'assets/images/cert_ms_sc200.jpg',
      keyTopics: [
        'Threat Mitigation with Microsoft Defender XDR',
        'KQL Queries & Incident Response',
        'SIEM & SOAR Operations in Microsoft Sentinel',
        'Threat Hunting & Playbook Automation',
      ],
    ),
    GlobalCertificate(
      id: 'cert_ms_az104',
      name: 'Azure Administrator Associate',
      vendorName: 'Microsoft',
      examCode: 'AZ-104',
      category: 'CloudOps',
      shortDescription:
          'Implement, manage, and monitor Microsoft Azure compute, storage, networking, and governance.',
      requiredPoints: 30,
      imageAsset: 'assets/images/cert_az104.jpg',
      keyTopics: [
        'Azure Identities, RBAC & Governance',
        'Virtual Networks & Storage Accounts',
        'Azure Compute, Containers & App Services',
        'Backup, Monitoring & High Availability',
      ],
    ),
    GlobalCertificate(
      id: 'cert_ms_az700',
      name: 'Azure Network Engineer Associate',
      vendorName: 'Microsoft',
      examCode: 'AZ-700',
      category: 'Networking',
      shortDescription:
          'Design, implement, and maintain core Azure hybrid networking, routing, and private access.',
      requiredPoints: 30,
      imageAsset: 'assets/images/cert_az700.jpg',
      keyTopics: [
        'Hybrid Connectivity & ExpressRoute',
        'Virtual WAN, Hub-and-Spoke & Routing',
        'Application Delivery & Load Balancing',
        'Private Link & Network Security Groups',
      ],
    ),
    GlobalCertificate(
      id: 'cert_aws_soa',
      name: 'AWS CloudOps Engineer Associate',
      vendorName: 'AWS',
      examCode: 'SOA-C03',
      category: 'CloudOps',
      shortDescription:
          'Deploy, operate, automate, and optimize scalable production workloads on AWS.',
      requiredPoints: 65,
      imageAsset: 'assets/images/cert_aws.jpg',
      keyTopics: [
        'CloudWatch Monitoring, Logging & Remediation',
        'High Availability, Auto Scaling & Reliability',
        'VPC Networking, Security & IAM Controls',
        'Automation, Backup & Cost Optimization',
      ],
    ),
    GlobalCertificate(
      id: 'cert_palo_pcnsp',
      name: 'Network Security Professional',
      vendorName: 'Palo Alto Networks',
      examCode: 'PCNSP',
      category: 'Cybersecurity',
      shortDescription:
          'Configure next-generation firewall defenses, App-ID policies, NAT, and threat prevention.',
      requiredPoints: 85,
      imageAsset: 'assets/images/cert_palo.jpg',
      keyTopics: [
        'Security Zones, App-ID & User-ID Policies',
        'NAT, Decryption & Perimeter Defense',
        'Threat Prevention & WildFire Analysis',
        'Site-to-Site & GlobalProtect VPNs',
      ],
    ),
    GlobalCertificate(
      id: 'cert_juniper_jncia',
      name: 'JNCIA-Junos (Associate)',
      vendorName: 'Juniper Networks',
      examCode: 'JN0-104',
      category: 'Networking',
      shortDescription:
          'Validate foundational Junos OS networking, routing policies, and operational CLI mastery.',
      requiredPoints: 85,
      imageAsset: 'assets/images/cert_juniper.jpg',
      keyTopics: [
        'Junos OS Architecture & Configuration CLI',
        'Routing Fundamentals & Routing Policies',
        'Firewall Filters & Operational Monitoring',
        'Switching & Interface Management',
      ],
    ),
    GlobalCertificate(
      id: 'cert_cisco_ccna',
      name: 'CCNA',
      vendorName: 'Cisco',
      examCode: 'Exam: 200-301',
      category: 'Networking',
      shortDescription:
          'Master IP connectivity, routing, switching, network access, and automation fundamentals.',
      requiredPoints: 120,
      imageAsset: 'assets/images/cert_ccna.jpg',
      keyTopics: [
        'Network Fundamentals & IPv4/IPv6 Subnetting',
        'VLANs, STP & Inter-VLAN Switching',
        'OSPF Dynamic Routing & IP Services',
        'Security Fundamentals & Programmability',
      ],
    ),
    GlobalCertificate(
      id: 'cert_cp_ccsa',
      name: 'CCSA (Security Administrator)',
      vendorName: 'Check Point',
      examCode: '156-215.82',
      category: 'Cybersecurity',
      shortDescription:
          'Deploy and administer Check Point Security Gateways, SmartConsole policies, and VPNs.',
      requiredPoints: 120,
      imageAsset: 'assets/images/cert_ccsa.jpg',
      keyTopics: [
        'Security Management & Gateway Deployment',
        'SmartConsole Policy Layers & NAT',
        'Logging, Monitoring & Threat Prevention',
        'Site-to-Site & Remote Access VPNs',
      ],
    ),
    GlobalCertificate(
      id: 'cert_meraki_ecms',
      name: 'Meraki Solutions Specialist',
      vendorName: 'Cisco | Meraki',
      examCode: '500-220 ECMS',
      category: 'SD-WAN',
      shortDescription:
          'Operate cloud-managed enterprise networks across Meraki MX, MS switches, and MR wireless.',
      requiredPoints: 120,
      imageAsset: 'assets/images/cert_meraki.jpg',
      keyTopics: [
        'Meraki Dashboard & Organization Governance',
        'Auto-VPN & SD-WAN Traffic Shaping',
        'Cloud Switching & Wireless RF Design',
        'API Automation & Troubleshooting',
      ],
    ),
    GlobalCertificate(
      id: 'cert_cisco_sdwan',
      name: 'SD-WAN Implementation',
      vendorName: 'Cisco',
      examCode: '300-415 ENSDWI',
      category: 'SD-WAN',
      shortDescription:
          'Design, deploy, and manage Cisco Catalyst SD-WAN overlays, controllers, and security policies.',
      requiredPoints: 120,
      imageAsset: 'assets/images/cert_sdwan.jpg',
      keyTopics: [
        'SD-WAN Controller & WAN Edge Architecture',
        'OMP Routing & Centralized Data Policies',
        'Application-Aware Routing & QoS',
        'Security Integration & Multi-Cloud',
      ],
    ),
    GlobalCertificate(
      id: 'cert_comptia_linux',
      name: 'Linux+',
      vendorName: 'CompTIA',
      examCode: 'XK0-006',
      category: 'Linux',
      shortDescription:
          'Administer production Linux systems, containers, shell automation, networking, and security.',
      requiredPoints: 155,
      imageAsset: 'assets/images/cert_linux.jpg',
      keyTopics: [
        'System Configuration, Storage & Services',
        'Security Hardening, SELinux & Firewalls',
        'Shell Scripting, Git & Container Ops',
        'Diagnostics & Performance Troubleshooting',
      ],
    ),
    GlobalCertificate(
      id: 'cert_cisco_ccnp',
      name: 'CCNP Enterprise',
      vendorName: 'Cisco',
      examCode: '350-401 + 300-410',
      category: 'Networking',
      shortDescription:
          'Advanced enterprise routing, BGP, SD-Access, network assurance, and infrastructure automation.',
      requiredPoints: 265,
      imageAsset: 'assets/images/cert_ccnp.jpg',
      keyTopics: [
        'Dual-Stack Architecture & Virtualization',
        'Advanced OSPF, EIGRP & BGP Routing',
        'Network Assurance, Telemetry & Security',
        'Python, NETCONF/RESTCONF Automation',
      ],
    ),
  ];

  /// Returns the next un-claimed certificate closest above [currentPoints],
  /// or null if every certificate in the catalog has been unlocked.
  static GlobalCertificate? nextTargetFor(
    int currentPoints, {
    Set<String> claimedIds = const {},
  }) {
    final locked = certificates
        .where((c) => !claimedIds.contains(c.id) && !c.isUnlocked(currentPoints))
        .toList()
      ..sort((a, b) => a.requiredPoints.compareTo(b.requiredPoints));
    return locked.isEmpty ? null : locked.first;
  }

  static int unlockedCountFor(int currentPoints) =>
      certificates.where((c) => c.isUnlocked(currentPoints)).length;
}
