SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.WorkflowStages', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TenderWorkflowStageProgress', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TenderWorkflowAssignments', N'U') IS NULL
    THROW 51220, 'Apply the finalized tender workflow schema before this migration.', 1;

BEGIN TRANSACTION;

UPDATE dbo.WorkflowStages
SET StatusOnApprove=N'Financial Bid Opening Approval Pending'
WHERE WorkflowVersion=2
  AND StageName=N'Final_JE_SecondLevelTenderDocumentVerification';

DECLARE @JeRoleId INT;
SELECT @JeRoleId=RoleId
FROM dbo.Roles
WHERE RoleCode=N'JE' AND IsActive=1;

IF @JeRoleId IS NULL
    THROW 51221, 'The active JE workflow role is required.', 1;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.WorkflowStages
    WHERE WorkflowVersion=2
      AND StageName=N'Final_JE_ReviewFinancialOpeningRejection'
)
BEGIN
    INSERT INTO dbo.WorkflowStages
        (StageOrder,StageName,StatusOnPending,StatusOnApprove,StatusOnReject,
         ApproverRoleId,IsActive,WorkflowVersion)
    SELECT COALESCE(MAX(StageOrder),0)+1,
           N'Final_JE_ReviewFinancialOpeningRejection',
           N'Financial Bid Opening Rejected',
           N'Financial Bid Opening Approval Pending',
           N'Financial Bid Opening Rejected',
           @JeRoleId,1,2
    FROM dbo.WorkflowStages
    WHERE WorkflowVersion=2;
END;

INSERT INTO dbo.TenderWorkflowStageProgress
    (TenderId,StageId,StageStatus,StartedAtUtc,AssignedUserId)
SELECT t.TenderId,s.StageId,
       CASE WHEN assignment.StageId=s.StageId THEN N'In Progress' ELSE N'Locked' END,
       CASE WHEN assignment.StageId=s.StageId THEN assignment.AssignedAtUtc ELSE NULL END,
       CASE WHEN assignment.StageId=s.StageId THEN assignment.AssignedUserId ELSE NULL END
FROM dbo.Tender t
INNER JOIN dbo.WorkflowStages s
    ON s.WorkflowVersion=2
   AND s.StageName=N'Final_JE_ReviewFinancialOpeningRejection'
   AND s.IsActive=1
LEFT JOIN dbo.TenderWorkflowAssignments assignment
    ON assignment.TenderId=t.TenderId AND assignment.IsCurrent=1
WHERE t.WorkflowVersion=2 AND t.IsDeleted=0
  AND NOT EXISTS
      (SELECT 1 FROM dbo.TenderWorkflowStageProgress progress
       WHERE progress.TenderId=t.TenderId AND progress.StageId=s.StageId);

IF OBJECT_ID(N'dbo.TenderSchemaMigrations', N'U') IS NOT NULL
   AND NOT EXISTS
       (SELECT 1 FROM dbo.TenderSchemaMigrations
        WHERE MigrationId=N'21-SIX-STEP-WORKFLOW')
    INSERT INTO dbo.TenderSchemaMigrations(MigrationId,Description)
    VALUES(N'21-SIX-STEP-WORKFLOW',
           N'Route JE document verification to financial opening approval and preserve JE review of Chairman returns');

COMMIT TRANSACTION;
