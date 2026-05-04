import 'package:dio/dio.dart';
import '../../models/scholarship.dart';
import '../local/database_helper.dart';

class ScholarshipApiException implements Exception {
  const ScholarshipApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ScholarshipService {
  ScholarshipService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );

  static const _apiKey = String.fromEnvironment('SCHOLARSHIP_API_KEY');
  final Dio _dio;

  Future<List<Scholarship>> search({
    required String query,
    required String country,
    required String level,
    required String deadline,
  }) async {
    if (_apiKey.isEmpty) {
      return DatabaseHelper.instance.searchScholarships(
          query: query, country: country, level: level, deadline: deadline);
    }

    try {
      final response = await _dio.post(
        'https://api.scholarshipapi.com/v1/search',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'q': [
            query,
            if (country != 'Any') country,
            if (level != 'Any') level,
          ].where((part) => part.trim().isNotEmpty).join(' '),
          'limit': 20,
          if (deadline != 'Any') 'status': 'open',
        },
      );

      final hits = response.data['hits'];
      if (hits is! List) return const [];
      return hits
          .whereType<Map>()
          .map((item) => Scholarship.fromApi(Map<String, dynamic>.from(item)))
          .where((item) => _matches(item, country, level, deadline))
          .toList();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401) {
        return DatabaseHelper.instance.searchScholarships(
            query: query, country: country, level: level, deadline: deadline);
      }
      return DatabaseHelper.instance.searchScholarships(
          query: query, country: country, level: level, deadline: deadline);
    }
  }

  bool _matches(
      Scholarship item, String country, String level, String deadline) {
    final countryOk = country == 'Any' ||
        _countryMatches(item.country, country) ||
        _countryMatches(item.locationCountry, country);
    final levelOk = level == 'Any' ||
        item.level.toLowerCase().contains(level.toLowerCase()) ||
        (level == 'Master' &&
            item.level.toLowerCase().contains('postgraduate'));
    final deadlineOk = deadline == 'Any' ||
        (deadline == 'Open only' && item.status.toLowerCase() == 'open');
    return countryOk && levelOk && deadlineOk;
  }

  bool _countryMatches(String value, String filter) {
    final normalizedValue = _normalizeCountry(value);
    final normalizedFilter = _normalizeCountry(filter);
    return normalizedValue.contains(normalizedFilter) ||
        normalizedFilter.contains(normalizedValue);
  }

  String _normalizeCountry(String value) {
    final lower = value.toLowerCase().trim();
    const aliases = {
      'uk': 'united kingdom',
      'great britain': 'united kingdom',
      'usa': 'united states',
      'us': 'united states',
      'america': 'united states',
      'korea': 'south korea',
    };
    return aliases[lower] ?? lower;
  }
}

const curatedScholarships = [
  Scholarship(
    name: 'Chevening Scholarship Program',
    provider: 'Chevening Awards',
    country: 'UK',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Nov 07',
    summary:
        'Fully funded Master degree in the United Kingdom for future leaders.',
    url: 'https://www.chevening.org/scholarships/',
    heroImageAsset: 'assets/images/chevening.png',
    locationName: 'London',
    locationCountry: 'United Kingdom',
    latitude: 51.5072,
    longitude: -0.1276,
    about:
        'Chevening is the UK Government international awards programme for outstanding emerging leaders. It supports a one-year Master degree in the United Kingdom and builds a global network of professionals who are ready to create positive change.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Leadership',
          detail: 'Clear leadership and influence examples'),
      ScholarshipRequirement(
          title: 'Academic Offer',
          detail: 'Apply to 3 eligible UK Master courses'),
      ScholarshipRequirement(
          title: 'Work Experience',
          detail: 'At least 2,800 hours of work experience'),
    ],
    importantDates: {
      'Application Deadline': 'Nov 2026',
      'Interview Phase': 'Feb - Apr',
      'Final Result': 'June 2027',
    },
  ),
  Scholarship(
    name: 'Fulbright Foreign Student Program',
    provider: 'Fulbright',
    country: 'USA',
    level: 'Graduate',
    status: 'open',
    deadlineLabel: 'Oct 15',
    summary:
        'Graduate study, research, and teaching assistantship opportunities in the United States.',
    url: 'https://foreign.fulbrightonline.org/',
    heroImageAsset: 'assets/images/article.png',
    locationName: 'Washington, D.C.',
    locationCountry: 'United States',
    latitude: 38.9072,
    longitude: -77.0369,
    about:
        'The Fulbright Foreign Student Program enables graduate students, young professionals, and artists from abroad to study and conduct research in the United States while strengthening mutual understanding between countries.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Language Proficiency',
          detail: 'TOEFL iBT or IELTS depending on program'),
      ScholarshipRequirement(
          title: 'Academic Record', detail: 'Strong undergraduate transcript'),
      ScholarshipRequirement(
          title: 'Study Objective',
          detail: 'Clear academic and cultural exchange goals'),
    ],
    importantDates: {
      'Application Deadline': 'Oct 15',
      'Interview Phase': 'Dec - Jan',
      'Final Result': 'March',
    },
  ),
  Scholarship(
    name: 'Erasmus Mundus Joint Masters',
    provider: 'European Union',
    country: 'Europe',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Jan-Mar',
    summary:
        'EU-funded international Master programs across partner universities in Europe.',
    url:
        'https://www.eacea.ec.europa.eu/scholarships/erasmus-mundus-catalogue_en',
    locationName: 'Brussels',
    locationCountry: 'Belgium',
    latitude: 50.8503,
    longitude: 4.3517,
    about:
        'Erasmus Mundus Joint Masters are high-level integrated study programmes delivered by international university consortia. Students usually study in at least two countries and graduate with a joint, double, or multiple degree.',
    fundingLabel: 'Full / Partial',
    scopeLabel: 'Europe + Global',
    requirements: [
      ScholarshipRequirement(
          title: 'Bachelor Degree',
          detail: 'Relevant first degree or equivalent'),
      ScholarshipRequirement(
          title: 'Motivation Letter',
          detail: 'Program-specific motivation and mobility fit'),
      ScholarshipRequirement(
          title: 'Language Proof',
          detail: 'English or programme language requirement'),
    ],
    importantDates: {
      'Catalogue Opens': 'Oct - Nov',
      'Application Deadline': 'Jan - Mar',
      'Result Window': 'Apr - Jun',
    },
  ),
  Scholarship(
    name: 'Australia Awards Scholarship',
    provider: 'Australian Government',
    country: 'Australia',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Apr 30',
    summary:
        'Long-term development awards for study at participating Australian institutions.',
    url: 'https://www.dfat.gov.au/people-to-people/australia-awards',
    locationName: 'Canberra',
    locationCountry: 'Australia',
    latitude: -35.2809,
    longitude: 149.13,
    about:
        'Australia Awards Scholarships are long-term awards administered by the Australian Government to build skills and knowledge for development impact in partner countries.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'Partner Countries',
    requirements: [
      ScholarshipRequirement(
          title: 'Development Impact',
          detail: 'Clear plan to contribute after study'),
      ScholarshipRequirement(
          title: 'English Proficiency', detail: 'IELTS/TOEFL/PTE as required'),
      ScholarshipRequirement(
          title: 'Relevant Experience',
          detail: 'Professional or community impact evidence'),
    ],
    importantDates: {
      'Application Opens': 'Feb',
      'Application Deadline': 'Apr 30',
      'Intake': 'Following year',
    },
  ),
  Scholarship(
    name: 'MEXT Scholarship',
    provider: 'Government of Japan',
    country: 'Japan',
    level: 'Undergraduate',
    status: 'open',
    deadlineLabel: 'May-Jun',
    summary:
        'Japanese government scholarship for undergraduate and postgraduate study in Japan.',
    url: 'https://www.studyinjapan.go.jp/en/planning/scholarship/',
    locationName: 'Tokyo',
    locationCountry: 'Japan',
    latitude: 35.6762,
    longitude: 139.6503,
    about:
        'MEXT is a Japanese Government scholarship supporting international students in undergraduate, research, master, doctoral, and specialized training tracks through embassy or university recommendation routes.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Academic Fit',
          detail: 'Relevant major or research direction'),
      ScholarshipRequirement(
          title: 'Research Plan',
          detail: 'Required for research/master/doctoral route'),
      ScholarshipRequirement(
          title: 'Selection Tests',
          detail: 'Embassy route may include written exams and interview'),
    ],
    importantDates: {
      'Embassy Opening': 'Apr - May',
      'Written Test': 'Jun - Jul',
      'Final Placement': 'Following year',
    },
  ),
  Scholarship(
    name: 'DAAD Scholarship',
    provider: 'DAAD',
    country: 'Germany',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Varies',
    summary:
        'Funding for international graduates pursuing study and research in Germany.',
    url: 'https://www.daad.de/en/studying-in-germany/scholarships/',
    locationName: 'Bonn',
    locationCountry: 'Germany',
    latitude: 50.7374,
    longitude: 7.0982,
    about:
        'DAAD offers a wide range of scholarships for graduates, doctoral candidates, researchers, and artists who want to study or conduct research in Germany.',
    fundingLabel: 'Monthly Stipend',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Academic Merit',
          detail: 'Strong academic record and fit with programme'),
      ScholarshipRequirement(
          title: 'Language Skills',
          detail: 'English or German proof based on course'),
      ScholarshipRequirement(
          title: 'Motivation',
          detail: 'Clear study/research purpose in Germany'),
    ],
    importantDates: {
      'Application Window': 'Aug - Nov',
      'Selection': 'Varies',
      'Study Start': 'Winter semester',
    },
  ),
  Scholarship(
    name: 'LPDP Scholarship',
    provider: 'Kementerian Keuangan RI',
    country: 'Global',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Batch schedule',
    summary:
        'Indonesian government scholarship for Master and Doctoral programs at selected universities.',
    url: 'https://lpdp.kemenkeu.go.id/',
    locationName: 'Jakarta',
    locationCountry: 'Indonesia',
    latitude: -6.2088,
    longitude: 106.8456,
    about:
        'LPDP funds Indonesian citizens for postgraduate study at selected domestic and overseas universities, with an emphasis on leadership, national contribution, and academic readiness.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'Indonesian Citizens',
    requirements: [
      ScholarshipRequirement(
          title: 'Citizenship', detail: 'Indonesian citizen'),
      ScholarshipRequirement(
          title: 'Contribution Essay',
          detail: 'Clear plan to contribute to Indonesia'),
      ScholarshipRequirement(
          title: 'Language Score',
          detail: 'Meets target university and LPDP requirements'),
    ],
    importantDates: {
      'Batch 1': 'Jan - Feb',
      'Batch 2': 'Jun - Jul',
      'Selection': 'Administrative, talent, interview',
    },
  ),
  Scholarship(
    name: 'GKS Global Korea Scholarship',
    provider: 'NIIED Korea',
    country: 'Korea',
    level: 'Undergraduate',
    status: 'open',
    deadlineLabel: 'Sep-Oct',
    summary:
        'Korean government scholarship for undergraduate and graduate programs.',
    url: 'https://www.studyinkorea.go.kr/',
    locationName: 'Seoul',
    locationCountry: 'South Korea',
    latitude: 37.5665,
    longitude: 126.978,
    about:
        'Global Korea Scholarship supports international students who want to pursue undergraduate or graduate degrees in South Korea while building global networks and Korean cultural understanding.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Academic Record',
          detail: 'Strong GPA and official transcripts'),
      ScholarshipRequirement(
          title: 'Recommendation', detail: 'Academic references required'),
      ScholarshipRequirement(
          title: 'Language Advantage',
          detail: 'TOPIK or English score can strengthen application'),
    ],
    importantDates: {
      'Embassy Track': 'Sep - Oct',
      'University Track': 'Feb - Mar',
      'Final Result': 'Varies',
    },
  ),
  Scholarship(
    name: 'Gates Cambridge Scholarship',
    provider: 'Gates Cambridge Trust',
    country: 'UK',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Dec-Jan',
    summary:
        'Full-cost postgraduate scholarship at the University of Cambridge for outstanding applicants.',
    url: 'https://www.gatescambridge.org/',
    locationName: 'Cambridge',
    locationCountry: 'United Kingdom',
    latitude: 52.2053,
    longitude: 0.1218,
    about:
        'Gates Cambridge funds outstanding applicants from outside the UK to pursue postgraduate study at the University of Cambridge with a focus on leadership and improving lives.',
    fundingLabel: 'Full Cost',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Cambridge Admission',
          detail: 'Apply for an eligible postgraduate course'),
      ScholarshipRequirement(
          title: 'Leadership', detail: 'Evidence of leadership capacity'),
      ScholarshipRequirement(
          title: 'Fit',
          detail: 'Strong reason for Cambridge and selected course'),
    ],
    importantDates: {
      'Course Deadline': 'Dec - Jan',
      'Shortlisting': 'Feb',
      'Interview': 'Mar',
    },
  ),
  Scholarship(
    name: 'Rhodes Scholarship',
    provider: 'Rhodes Trust',
    country: 'UK',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Varies',
    summary:
        'Prestigious postgraduate award for study at the University of Oxford.',
    url: 'https://www.rhodeshouse.ox.ac.uk/scholarships/',
    locationName: 'Oxford',
    locationCountry: 'United Kingdom',
    latitude: 51.752,
    longitude: -1.2577,
    about:
        'The Rhodes Scholarship supports exceptional students for postgraduate study at Oxford, emphasizing academic excellence, character, leadership, and commitment to service.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'Selected Countries',
    requirements: [
      ScholarshipRequirement(
          title: 'Academic Excellence',
          detail: 'Outstanding undergraduate record'),
      ScholarshipRequirement(
          title: 'Leadership and Service',
          detail: 'Demonstrated public-minded leadership'),
      ScholarshipRequirement(
          title: 'Oxford Course Fit',
          detail: 'Eligible postgraduate course selection'),
    ],
    importantDates: {
      'Applications': 'Jun - Oct',
      'Interviews': 'Nov',
      'Oxford Start': 'Following year',
    },
  ),
  Scholarship(
    name: 'Vanier Canada Graduate Scholarship',
    provider: 'Government of Canada',
    country: 'Canada',
    level: 'PhD',
    status: 'open',
    deadlineLabel: 'Institutional deadline',
    summary:
        'Doctoral scholarship for world-class students in health, natural sciences, engineering, social sciences, and humanities.',
    url: 'https://vanier.gc.ca/',
    locationName: 'Ottawa',
    locationCountry: 'Canada',
    latitude: 45.4215,
    longitude: -75.6972,
    about:
        'The Vanier CGS attracts and retains world-class doctoral students by supporting research excellence, leadership, and academic achievement at Canadian institutions.',
    fundingLabel: 'CAD 50,000/year',
    scopeLabel: 'Doctoral',
    requirements: [
      ScholarshipRequirement(
          title: 'Nomination',
          detail: 'Must be nominated by a Canadian institution'),
      ScholarshipRequirement(
          title: 'Research Excellence',
          detail: 'Strong doctoral research proposal'),
      ScholarshipRequirement(
          title: 'Leadership', detail: 'Leadership and impact evidence'),
    ],
    importantDates: {
      'Institution Deadline': 'Varies',
      'National Deadline': 'Oct - Nov',
      'Result': 'Spring',
    },
  ),
  Scholarship(
    name: 'Swedish Institute Scholarship',
    provider: 'Swedish Institute',
    country: 'Sweden',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Feb',
    summary:
        'Scholarship for global professionals pursuing eligible Master programmes in Sweden.',
    url: 'https://si.se/en/apply/scholarships/',
    locationName: 'Stockholm',
    locationCountry: 'Sweden',
    latitude: 59.3293,
    longitude: 18.0686,
    about:
        'The Swedish Institute Scholarship supports future global leaders who want to study a Master programme in Sweden and contribute to sustainable development.',
    fundingLabel: 'Tuition + Living',
    scopeLabel: 'Global Professionals',
    requirements: [
      ScholarshipRequirement(
          title: 'Work Experience', detail: 'Relevant professional experience'),
      ScholarshipRequirement(
          title: 'Leadership', detail: 'Leadership from work or civil society'),
      ScholarshipRequirement(
          title: 'University Admission',
          detail: 'Apply through University Admissions Sweden'),
    ],
    importantDates: {
      'University Deadline': 'Jan',
      'SI Application': 'Feb',
      'Result': 'Apr',
    },
  ),
  Scholarship(
    name: 'Chinese Government Scholarship',
    provider: 'China Scholarship Council',
    country: 'China',
    level: 'Undergraduate',
    status: 'open',
    deadlineLabel: 'Jan-Apr',
    summary:
        'Scholarships for international students pursuing degree programmes at Chinese universities.',
    url: 'https://www.campuschina.org/',
    locationName: 'Beijing',
    locationCountry: 'China',
    latitude: 39.9042,
    longitude: 116.4074,
    about:
        'The Chinese Government Scholarship supports international students through bilateral, university, and programme routes for undergraduate and postgraduate study in China.',
    fundingLabel: 'Full / Partial',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'University Choice',
          detail: 'Select eligible Chinese universities'),
      ScholarshipRequirement(
          title: 'Health Form',
          detail: 'Foreigner physical examination form may be required'),
      ScholarshipRequirement(
          title: 'Language', detail: 'Chinese or English programme proof'),
    ],
    importantDates: {
      'Application': 'Jan - Apr',
      'Review': 'May - Jul',
      'Admission': 'Aug - Sep',
    },
  ),
  Scholarship(
    name: 'New Zealand Manaaki Scholarship',
    provider: 'New Zealand Government',
    country: 'New Zealand',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Feb-Mar',
    summary:
        'Scholarship for eligible countries to study in New Zealand and support development outcomes.',
    url: 'https://www.nzscholarships.govt.nz/',
    locationName: 'Wellington',
    locationCountry: 'New Zealand',
    latitude: -41.2865,
    longitude: 174.7762,
    about:
        'Manaaki New Zealand Scholarships support students from eligible countries to gain skills and knowledge that contribute to their home country development.',
    fundingLabel: 'Full Coverage',
    scopeLabel: 'Eligible Countries',
    requirements: [
      ScholarshipRequirement(
          title: 'Development Relevance',
          detail: 'Study plan linked to home country needs'),
      ScholarshipRequirement(
          title: 'Academic Entry',
          detail: 'Meet university admission criteria'),
      ScholarshipRequirement(
          title: 'English Readiness',
          detail: 'English score may be requested after selection'),
    ],
    importantDates: {
      'Application Window': 'Feb - Mar',
      'Assessment': 'Apr - Aug',
      'Study Start': 'Following year',
    },
  ),
  Scholarship(
    name: 'Knight-Hennessy Scholars',
    provider: 'Stanford University',
    country: 'USA',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Oct',
    summary:
        'Graduate scholarship at Stanford for multidisciplinary leaders with civic mindset.',
    url: 'https://knight-hennessy.stanford.edu/',
    locationName: 'Stanford',
    locationCountry: 'United States',
    latitude: 37.4275,
    longitude: -122.1697,
    about:
        'Knight-Hennessy Scholars funds graduate study at Stanford and develops leaders prepared to address complex global challenges across disciplines.',
    fundingLabel: 'Full Funding',
    scopeLabel: 'International',
    requirements: [
      ScholarshipRequirement(
          title: 'Stanford Admission',
          detail: 'Apply to an eligible Stanford graduate program'),
      ScholarshipRequirement(
          title: 'Leadership',
          detail: 'Independence of thought and purposeful leadership'),
      ScholarshipRequirement(
          title: 'Essays + Video',
          detail: 'Complete KHS-specific application materials'),
    ],
    importantDates: {
      'KHS Deadline': 'Oct',
      'Program Deadline': 'Varies',
      'Finalists': 'Feb',
    },
  ),
];
