import {
  Collection,
  OfficeBuilding,
  Suitcase,
  School,
  Medal,
  Place,
  Grid,
  Reading,
  Cpu,
  ChatLineSquare,
} from '@element-plus/icons-vue'
import type { CatalogName } from '../../api/mappings'

export const catalogIcons = {
  all: Collection,
  position: Suitcase,
  skill: Cpu,
  industry: OfficeBuilding,
  company: Grid,
  certificate: Medal,
  language: ChatLineSquare,
  region: Place,
  school: School,
  major: Reading,
} satisfies Record<CatalogName | 'all', typeof Collection>
