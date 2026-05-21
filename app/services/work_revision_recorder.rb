class WorkRevisionRecorder
  def self.record!(work:, user:, summary:, changed_fields:)
    work.with_lock do
      revision_number = work.current_revision_number + 1
      revision = work.work_revisions.create!(
        user:,
        revision_number:,
        summary:,
        changed_fields: Array(changed_fields).map(&:to_s),
        snapshot: WorkSnapshot.build(work)
      )
      work.update!(current_revision_number: revision_number)
      revision
    end
  end
end
