/// Public base URL used in shared dish links. Point this at the Firebase
/// Hosting domain (or custom domain) that serves /batch/:id landing pages.
const String kShareBaseUrl = 'https://food-share-260e6.web.app';

String batchShareUrl(String batchId) => '$kShareBaseUrl/batch/$batchId';
