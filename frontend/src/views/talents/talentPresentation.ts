import type { TalentSummary } from '../../api/talents'
import { formatResumePeriod } from '../resumes/resumePresentation'

export function talentJobPeriod(row: TalentSummary, mode: 'detail' | 'list' = 'detail') {
  return formatResumePeriod({
    startDate: row.latestJobStartDate, startPrecision: row.latestJobStartPrecision,
    endDate: row.latestJobEndDate, endPrecision: row.latestJobEndPrecision,
    isOngoing: row.latestJobIsOngoing,
  }, mode)
}
