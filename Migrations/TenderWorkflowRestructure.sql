SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.Tender', N'U') IS NULL
   OR OBJECT_ID(N'dbo.WorkflowStages', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TenderWorkflowAssignments', N'U') IS NULL
    THROW 51200, 'Apply the core tender workflow schema before this migration.', 1;

BEGIN TRANSACTION;

IF COL_LENGTH(N'dbo.TenderDocuments', N'DocumentDescription') IS NULL
    ALTER TABLE dbo.TenderDocuments ADD DocumentDescription NVARCHAR(2000) NULL;

IF EXISTS
(
    SELECT 1 FROM sys.check_constraints
    WHERE parent_object_id=OBJECT_ID(N'dbo.TenderDocuments')
      AND name=N'CK_TenderDocuments_DocumentTypeId_Required'
)
    ALTER TABLE dbo.TenderDocuments
        DROP CONSTRAINT CK_TenderDocuments_DocumentTypeId_Required;

IF OBJECT_ID(N'dbo.TenderDocumentFileHistory', N'U') IS NOT NULL
BEGIN
    IF COL_LENGTH(N'dbo.TenderDocumentFileHistory', N'DocumentDescription') IS NULL
        ALTER TABLE dbo.TenderDocumentFileHistory ADD DocumentDescription NVARCHAR(2000) NULL;
    IF COL_LENGTH(N'dbo.TenderDocumentFileHistory', N'DocumentRevision') IS NULL
        ALTER TABLE dbo.TenderDocumentFileHistory ADD DocumentRevision INT NOT NULL
            CONSTRAINT DF_TenderDocumentFileHistory_DocumentRevision DEFAULT(1) WITH VALUES;
END;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.WorkflowStages
    WHERE WorkflowVersion=2 AND StageName=N'Final_JE_SecondLevelTenderDocumentVerification'
)
BEGIN
    UPDATE dbo.WorkflowStages
    SET StageOrder=StageOrder+1000
    WHERE WorkflowVersion=2 AND StageOrder>=103;

    UPDATE dbo.WorkflowStages
    SET StageOrder=StageOrder-999
    WHERE WorkflowVersion=2 AND StageOrder>=1103;

    DECLARE @JeRoleId INT;
    SELECT @JeRoleId=RoleId FROM dbo.Roles
    WHERE RoleCode=N'JE' AND IsActive=1;

    IF @JeRoleId IS NULL
        THROW 51201, 'The active JE workflow role is required.', 1;

    UPDATE dbo.WorkflowStages
    SET StatusOnApprove=N'Pending JE Document Verification'
    WHERE WorkflowVersion=2 AND StageName=N'Final_Cell_InitialTenderDocumentVerification';

    INSERT INTO dbo.WorkflowStages
        (StageOrder,StageName,StatusOnPending,StatusOnApprove,StatusOnReject,
         ApproverRoleId,IsActive,WorkflowVersion)
    VALUES
        (103,N'Final_JE_SecondLevelTenderDocumentVerification',
         N'Pending JE Document Verification',N'Submitted',
         N'Pending Tender Cell Verification',@JeRoleId,1,2);
END;

UPDATE dbo.WorkflowStages
SET StatusOnApprove=N'Awaiting Contractor Submission'
WHERE WorkflowVersion=2 AND StageName=N'Final_Cell_CreateShortfall';

IF OBJECT_ID(N'dbo.TenderWorkflowStageProgress', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TenderWorkflowStageProgress
    (
        StageProgressId BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_TenderWorkflowStageProgress PRIMARY KEY,
        TenderId INT NOT NULL
            CONSTRAINT FK_TenderWorkflowStageProgress_Tender REFERENCES dbo.Tender(TenderId),
        StageId INT NOT NULL
            CONSTRAINT FK_TenderWorkflowStageProgress_Stage REFERENCES dbo.WorkflowStages(StageId),
        StageStatus NVARCHAR(20) NOT NULL,
        StartedAtUtc DATETIME2(0) NULL,
        CompletedAtUtc DATETIME2(0) NULL,
        AssignedUserId INT NULL
            CONSTRAINT FK_TenderWorkflowStageProgress_User REFERENCES dbo.Users(UserId),
        Remarks NVARCHAR(2000) NULL,
        UpdatedAtUtc DATETIME2(0) NOT NULL
            CONSTRAINT DF_TenderWorkflowStageProgress_UpdatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_TenderWorkflowStageProgress_TenderStage UNIQUE(TenderId,StageId),
        CONSTRAINT CK_TenderWorkflowStageProgress_Status CHECK
            (StageStatus IN (N'Not Started',N'Pending',N'In Progress',N'Completed',N'Returned',
                             N'Rejected',N'Locked',N'Conditional',N'Not Applicable'))
    );
END;

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE object_id=OBJECT_ID(N'dbo.TenderWorkflowStageProgress')
      AND name=N'IX_TenderWorkflowStageProgress_Tender'
)
    CREATE INDEX IX_TenderWorkflowStageProgress_Tender
        ON dbo.TenderWorkflowStageProgress(TenderId,StageId);

INSERT INTO dbo.TenderWorkflowStageProgress
    (TenderId,StageId,StageStatus,StartedAtUtc,CompletedAtUtc,AssignedUserId,Remarks)
SELECT t.TenderId,s.StageId,
       CASE
           WHEN currentAssignment.StageId=s.StageId THEN N'In Progress'
           WHEN latestStageAction.NewStatus=s.StatusOnReject
                AND s.StatusOnReject<>s.StatusOnApprove THEN N'Returned'
           WHEN latestStageAction.StageId IS NOT NULL THEN N'Completed'
           WHEN s.StageName=N'Final_Cell_CreateShortfall'
                AND currentStage.StageOrder>s.StageOrder THEN N'Not Applicable'
           WHEN s.StageName=N'Final_Cell_CreateShortfall' THEN N'Conditional'
           ELSE N'Locked'
       END,
       CASE WHEN currentAssignment.StageId=s.StageId THEN currentAssignment.AssignedAtUtc
            ELSE latestStageAction.ActionAtUtc END,
       CASE WHEN currentAssignment.StageId=s.StageId THEN NULL
            ELSE latestStageAction.ActionAtUtc END,
       CASE WHEN currentAssignment.StageId=s.StageId THEN currentAssignment.AssignedUserId
            ELSE latestStageAction.UserId END,
       latestStageAction.Remarks
FROM dbo.Tender t
INNER JOIN dbo.WorkflowStages s ON s.WorkflowVersion=2 AND s.IsActive=1
LEFT JOIN dbo.TenderWorkflowAssignments currentAssignment
    ON currentAssignment.TenderId=t.TenderId AND currentAssignment.IsCurrent=1
LEFT JOIN dbo.WorkflowStages currentStage ON currentStage.StageId=currentAssignment.StageId
OUTER APPLY
(
    SELECT TOP (1) h.StageId,h.NewStatus,h.ActionAtUtc,h.UserId,h.Remarks
    FROM dbo.TenderWorkflowHistory h
    WHERE h.TenderId=t.TenderId AND h.WorkflowVersion=2
      AND h.PreviousStageName=s.StageName
    ORDER BY h.ActionAtUtc DESC,h.WorkflowHistoryId DESC
) latestStageAction
WHERE t.WorkflowVersion=2 AND t.IsDeleted=0
  AND NOT EXISTS
      (SELECT 1 FROM dbo.TenderWorkflowStageProgress p
       WHERE p.TenderId=t.TenderId AND p.StageId=s.StageId);

IF OBJECT_ID(N'dbo.TenderSchemaMigrations', N'U') IS NOT NULL
   AND NOT EXISTS
       (SELECT 1 FROM dbo.TenderSchemaMigrations WHERE MigrationId=N'20-WORKFLOW-RESTRUCTURE')
    INSERT INTO dbo.TenderSchemaMigrations(MigrationId,Description)
    VALUES(N'20-WORKFLOW-RESTRUCTURE',
           N'JE second-level document verification, stage progress, dynamic document metadata, and direct contractor shortfalls');

COMMIT TRANSACTION;
