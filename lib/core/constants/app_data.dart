import '../../shared/models/course_model.dart';
import '../../shared/models/reward_models.dart';
import '../../shared/models/student_model.dart';

/// Sample UI data matching the IPST Academy Rewards reference designs.
/// Replace with API/repository responses during backend integration.
class AppData {
  AppData._();

  static const StudentProfile currentStudent = StudentProfile(
    name: 'Rahul Sharma',
    studentId: 'IPST25001',
    email: 'rahul.sharma@ipst.ac.in',
    mobile: '9876543210',
    program: '3-Year Program',
    batch: '2025 – 2028',
    referralCode: 'RAHUL245',
    availablePoints: 120,
    totalReferrals: 6,
    successfulAdmissions: 4,
    referralPointsEarned: 80,
    attendancePercentage: 92.4,
  );

  static const List<String> registrationPrograms = [
    '2-Year Program (4 Semester Tests)',
    '3-Year Program (6 Semester Tests)',
  ];

  static const List<String> registrationCourses = [
    'CCNA (Networking)',
    'CompTIA Linux+',
    'AWS Cloud',
    'Palo Alto / Check Point',
    'Cisco Meraki Cloud',
    'CCNP',
  ];

  static const List<CourseItem> courses = [
    CourseItem(
      id: 'ccna',
      title: 'CCNA (Networking)',
      shortTitle: 'CCNA',
      duration: '6 Months',
      category: 'Certification',
      points: 120,
      vendor: VendorType.cisco,
      status: CourseStatus.inProgress,
      progress: 0.72,
      description:
          'Master networking fundamentals, IP connectivity, routing, switching, and security basics for Cisco CCNA global certification.',
      modules: [
        'Network Fundamentals & OSI Model',
        'IP Addressing, Subnetting & VLANs',
        'OSPF Routing & Switching',
        'Network Security & Automation Basics',
      ],
    ),
    CourseItem(
      id: 'linux_plus',
      title: 'Linux+',
      shortTitle: 'Linux+',
      duration: '6 Months',
      category: 'Certification',
      points: 180,
      vendor: VendorType.comptiaLinux,
      status: CourseStatus.inProgress,
      progress: 0.45,
      description:
          'Hands-on system administration covering Linux shell scripting, permissions, services, networking, and security.',
      modules: [
        'System Architecture & Package Management',
        'Shell Scripting & Process Control',
        'Storage, Networking & Firewalld',
        'Troubleshooting & Security Hardening',
      ],
    ),
    CourseItem(
      id: 'aws_cloud',
      title: 'AWS Cloud',
      shortTitle: 'AWS Cloud',
      duration: '6 Months',
      category: 'Cloud Computing',
      points: 60,
      vendor: VendorType.aws,
      status: CourseStatus.completed,
      progress: 1.0,
      description:
          'Build and deploy scalable cloud infrastructure using core AWS compute, storage, IAM, and VPC services.',
      modules: [
        'Cloud Concepts & IAM Security',
        'EC2, S3 & Load Balancing',
        'VPC Networking & Subnets',
        'Monitoring & Cost Optimization',
      ],
    ),
    CourseItem(
      id: 'palo_alto',
      title: 'Palo Alto',
      shortTitle: 'Palo Alto',
      duration: '6 Months',
      category: 'Security',
      points: 80,
      vendor: VendorType.paloAlto,
      status: CourseStatus.inProgress,
      progress: 0.30,
      description:
          'Next-generation firewall deployment, App-ID, Threat Prevention, VPN tunnels, and enterprise perimeter defense.',
      modules: [
        'Firewall Architecture & Zones',
        'Security Policies & NAT',
        'App-ID, User-ID & Threat Prevention',
        'Site-to-Site & GlobalProtect VPN',
      ],
    ),
    CourseItem(
      id: 'meraki',
      title: 'Cisco Meraki Cloud',
      shortTitle: 'Meraki Cloud',
      duration: '4 Months',
      category: 'Cloud Networking',
      points: 80,
      vendor: VendorType.meraki,
      status: CourseStatus.completed,
      progress: 1.0,
      description:
          'Cloud-managed enterprise switching, wireless LAN, SD-WAN, and centralized dashboard operations.',
      modules: [
        'Meraki Dashboard & Organization Setup',
        'Cloud-Managed Switches & VLANs',
        'MR Wireless Access Points & RF',
        'MX Security & Auto-VPN',
      ],
    ),
    CourseItem(
      id: 'ccnp',
      title: 'CCNP',
      shortTitle: 'CCNP',
      duration: '8 Months',
      category: 'Advanced Certification',
      points: 200,
      vendor: VendorType.ccnp,
      status: CourseStatus.inProgress,
      progress: 0.20,
      description:
          'Enterprise routing, BGP, SD-Access, network assurance, and automation for senior network engineering roles.',
      modules: [
        'Enterprise Architecture & Virtualization',
        'Advanced OSPF & BGP Routing',
        'Network Assurance & Telemetry',
        'Python & REST API Automation',
      ],
    ),
  ];

  static const List<PointsHistoryItem> pointsHistory = [
    PointsHistoryItem(
      id: 'ph_1',
      title: 'Referral Admission',
      date: '12 Nov 2025',
      points: 20,
      type: PointsEntryType.referral,
    ),
    PointsHistoryItem(
      id: 'ph_2',
      title: 'Attendance Bonus',
      date: '05 Nov 2025',
      points: 10,
      type: PointsEntryType.attendance,
    ),
    PointsHistoryItem(
      id: 'ph_3',
      title: 'Assignment Performance',
      date: '02 Nov 2025',
      points: 15,
      type: PointsEntryType.assignment,
    ),
    PointsHistoryItem(
      id: 'ph_4',
      title: 'Semester Test Bonus',
      date: '28 Oct 2025',
      points: 10,
      type: PointsEntryType.semesterTest,
    ),
  ];

  static const List<RedemptionHistoryItem> redemptionHistory = [
    RedemptionHistoryItem(
      id: 'rh_1',
      certificationTitle: 'AWS Cloud Certification',
      date: '18 Oct 2025',
      pointsUsed: 60,
      status: RedemptionStatus.approved,
      vendor: VendorType.aws,
    ),
  ];

  static const List<RedeemableCertification> redeemableCertifications = [
    RedeemableCertification(
      id: 'red_ccna',
      title: 'CCNA',
      subtitle: 'Cisco Networking Certification',
      requiredPoints: 120,
      vendor: VendorType.cisco,
    ),
    RedeemableCertification(
      id: 'red_linux',
      title: 'Linux+',
      subtitle: 'CompTIA Linux+ Certification',
      requiredPoints: 180,
      vendor: VendorType.comptiaLinux,
    ),
    RedeemableCertification(
      id: 'red_aws',
      title: 'AWS Cloud',
      subtitle: 'AWS Cloud Practitioner Voucher',
      requiredPoints: 60,
      vendor: VendorType.aws,
    ),
    RedeemableCertification(
      id: 'red_palo_alto',
      title: 'Palo Alto / Check Point',
      subtitle: 'Network Security Certification',
      requiredPoints: 80,
      vendor: VendorType.paloAlto,
    ),
    RedeemableCertification(
      id: 'red_meraki',
      title: 'Cisco Meraki Cloud',
      subtitle: 'Cloud Managed Networking',
      requiredPoints: 80,
      vendor: VendorType.meraki,
    ),
    RedeemableCertification(
      id: 'red_ccnp',
      title: 'CCNP',
      subtitle: 'Cisco Enterprise Certification',
      requiredPoints: 200,
      vendor: VendorType.ccnp,
    ),
  ];

  static const List<RewardRuleItem> academicRewardRules = [
    RewardRuleItem(
      title: 'Semester Test (Every 6 Months)',
      criteria: 'Top 3 Candidates in Semester Examination',
      rewardLabel: 'Up to 10 Points',
    ),
    RewardRuleItem(
      title: 'Test Marks (>= 80%)',
      criteria: 'Score 80% or above in semester evaluation',
      rewardLabel: '5 Points / Sem',
    ),
    RewardRuleItem(
      title: 'Attendance (>= 90%)',
      criteria: 'Maintain 90% or higher attendance',
      rewardLabel: '10 Points (Program Based)',
    ),
    RewardRuleItem(
      title: 'Mock Test / Interview, etc.',
      criteria: 'Active participation & performance',
      rewardLabel: 'Additional Points',
    ),
  ];

  static const List<AppNotificationItem> notifications = [
    AppNotificationItem(
      id: 'n_1',
      title: 'Referral Reward Credited!',
      body: 'You earned +20 reward points for a successful referral admission.',
      timeAgo: '2h ago',
      isUnread: true,
    ),
    AppNotificationItem(
      id: 'n_2',
      title: 'Semester Test Schedule Updated',
      body: 'Next 6-month semester assessment is scheduled for next month.',
      timeAgo: '3d ago',
      isUnread: false,
    ),
  ];
}
