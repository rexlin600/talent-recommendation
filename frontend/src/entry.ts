// Keep the first selection independent of Vue, the workbench and its styles.
// A cancelled or mismatched navigation cannot consume this request.
import { prepareDocument } from './views/recommendations/liveSelection'

prepareDocument(new URL(location.href), import.meta.env.BASE_URL)
void import('./main')
