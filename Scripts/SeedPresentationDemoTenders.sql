SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'tender_tracking'
    THROW 51200, 'Presentation demo seeding is restricted to the tender_tracking database.', 1;
IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY('MachineName'))) <> UPPER(HOST_NAME())
    THROW 51201, 'Presentation demo seeding must run against SQL Server on this development machine.', 1;

DECLARE @Now datetime2(7) = SYSUTCDATETIME();
DECLARE @JeRoleId int;
DECLARE @CellRoleId int;
DECLARE @SamitiRoleId int;
DECLARE @AuditRoleId int;
DECLARE @JeUserId int;
DECLARE @CellUserId int;
DECLARE @SamitiUserId int;
DECLARE @AuditUserId int;
DECLARE @FinancialYear nvarchar(9);
DECLARE @TenderTypeId int;
DECLARE @ScopeDocumentTypeId int;
DECLARE @TechnicalDocumentTypeId int;
DECLARE @FinancialDocumentTypeId int;
DECLARE @BaseCreatedUtc datetime2(7) = DATEADD(DAY,-50,@Now);

SELECT @JeRoleId=RoleId FROM dbo.Roles WHERE RoleCode=N'JE' AND IsActive=1;
SELECT @CellRoleId=RoleId FROM dbo.Roles WHERE RoleCode=N'TENDER_CELL' AND IsActive=1;
SELECT @SamitiRoleId=RoleId FROM dbo.Roles WHERE RoleCode=N'CHAIRMAN' AND IsActive=1;
SELECT @AuditRoleId=RoleId FROM dbo.Roles WHERE RoleCode=N'DIRECTOR_AUDITOR' AND IsActive=1;

IF @JeRoleId IS NULL OR @CellRoleId IS NULL OR @SamitiRoleId IS NULL OR @AuditRoleId IS NULL
    THROW 51202, 'The four active workflow roles are required before presentation demo seeding.', 1;
IF (SELECT COUNT(*) FROM dbo.Users WHERE RoleId=@JeRoleId AND IsActive=1)<>1 OR
   (SELECT COUNT(*) FROM dbo.Users WHERE RoleId=@CellRoleId AND IsActive=1)<>1 OR
   (SELECT COUNT(*) FROM dbo.Users WHERE RoleId=@SamitiRoleId AND IsActive=1)<>1 OR
   (SELECT COUNT(*) FROM dbo.Users WHERE RoleId=@AuditRoleId AND IsActive=1)<>1
    THROW 51203, 'Expected exactly one active user for each of the four workflow roles.', 1;

SELECT @JeUserId=UserId FROM dbo.Users WHERE RoleId=@JeRoleId AND IsActive=1;
SELECT @CellUserId=UserId FROM dbo.Users WHERE RoleId=@CellRoleId AND IsActive=1;
SELECT @SamitiUserId=UserId FROM dbo.Users WHERE RoleId=@SamitiRoleId AND IsActive=1;
SELECT @AuditUserId=UserId FROM dbo.Users WHERE RoleId=@AuditRoleId AND IsActive=1;
SELECT TOP (1) @FinancialYear=FinancialYear
FROM dbo.FinancialYears WHERE IsActive=1 ORDER BY SortOrder DESC,StartDate DESC;
SELECT @TenderTypeId=TenderCategoryId FROM dbo.TenderTypes WHERE TypeName=N'30 Days' AND IsActive=1;
SELECT @ScopeDocumentTypeId=DocumentTypeId FROM dbo.DocumentTypes WHERE TypeName=N'Scope of Work' AND IsActive=1;
SELECT @TechnicalDocumentTypeId=DocumentTypeId
FROM dbo.DocumentTypes WHERE TypeName=N'Technical Requirements' AND IsActive=1;
SELECT @FinancialDocumentTypeId=DocumentTypeId
FROM dbo.DocumentTypes WHERE TypeName=N'Financial Requirements' AND IsActive=1;

IF @FinancialYear IS NULL OR @TenderTypeId IS NULL OR
   @ScopeDocumentTypeId IS NULL OR @TechnicalDocumentTypeId IS NULL OR
   @FinancialDocumentTypeId IS NULL
    THROW 51204, 'Required active financial year, tender category, or document categories are missing.', 1;

DECLARE @Seeds TABLE
(
    DemoNumber int NOT NULL PRIMARY KEY,
    TenderNumber nvarchar(50) NOT NULL UNIQUE,
    TrackingId nvarchar(100) NOT NULL UNIQUE,
    Title nvarchar(300) NOT NULL,
    Description nvarchar(max) NOT NULL,
    DepartmentName nvarchar(150) NOT NULL,
    TenderCategory nvarchar(100) NOT NULL,
    EstimatedAmount decimal(18,2) NOT NULL,
    WinningBidAmount decimal(18,2) NOT NULL,
    OtherBidAmount decimal(18,2) NOT NULL,
    WinningBidderName nvarchar(150) NOT NULL,
    OtherBidderName nvarchar(150) NOT NULL,
    WinningBidderRegistration nvarchar(100) NOT NULL,
    OtherBidderRegistration nvarchar(100) NOT NULL,
    WorkOrderNumber nvarchar(50) NOT NULL,
    AgreementNumber nvarchar(50) NOT NULL
);

INSERT INTO @Seeds VALUES
(1,N'DEMO-SMC-001',N'DEMO-SMC-TRACK-001',
 N'DEMO - North Canal Road Resurfacing and Footpath Renewal',
 N'DEMONSTRATION DATA – NOT A LIVE TENDER. Fictional City Engineer package for resurfacing an illustrative North Canal approach, renewing selected footpaths and kerbs, restoring drainage tie-ins, and maintaining safe pedestrian access. No real municipal project or procurement is represented.',
 N'City Engineer',N'Road Construction and Improvement',7850000.00,7612500.00,7790000.00,
 N'DEMO Kaveri Roadworks Consortium',N'DEMO Granite Civic Works Group',
 N'DEMO-SMC-REG-001',N'DEMO-SMC-REG-002',N'DEMO-SMC-WO-001',N'DEMO-SMC-AGR-001'),
(2,N'DEMO-SMC-002',N'DEMO-SMC-TRACK-002',
 N'DEMO - East Reservoir Water Supply Pipeline Extension',
 N'DEMONSTRATION DATA – NOT A LIVE TENDER. Fictional Public Health Engineering package for an illustrative distribution main, isolation valves, service connections, pressure testing, and surface reinstatement. No actual network or confidential municipal records are included.',
 N'PHE',N'Public Health Engineering - Water Supply',6420000.00,6151200.00,6370500.00,
 N'DEMO Bluewell Water Network Partners',N'DEMO Clearflow Utility Works',
 N'DEMO-SMC-REG-003',N'DEMO-SMC-REG-004',N'DEMO-SMC-WO-002',N'DEMO-SMC-AGR-002'),
(3,N'DEMO-SMC-003',N'DEMO-SMC-TRACK-003',
 N'DEMO - Zone 1 Road and Drainage Maintenance Package',
 N'DEMONSTRATION DATA – NOT A LIVE TENDER. Fictional Zone 1 package for pavement patching, drain lining repairs, inlet clearing, safe work-zone management, and reinstatement. Locations and quantities are illustrative only.',
 N'Zone 1',N'Road and Drainage Maintenance',4875000.00,4780000.00,4860000.00,
 N'DEMO Saffron Road and Drainage Works',N'DEMO Central Ward Infrastructure Group',
 N'DEMO-SMC-REG-005',N'DEMO-SMC-REG-006',N'DEMO-SMC-WO-003',N'DEMO-SMC-AGR-003');

DECLARE @ExistingCount int =
(
    SELECT COUNT(*) FROM dbo.Tender t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
);

IF @ExistingCount>0
BEGIN
    IF @ExistingCount<>3
        THROW 51205, 'A partial set of presentation demo tenders already exists; no existing record was changed.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.TenderDocuments
        (
            TenderId,DocumentType,FileName,FilePath,UploadedBy,UploadedDate,DocumentTypeId,
            DocumentName,Remarks,FileExtension,FileSizeBytes,VerificationStatus,VerificationRemarks,
            VerifiedBy,VerifiedAtUtc,MimeType,DocumentRevision,DocumentDescription
        )
        SELECT t.TenderId,N'Financial Requirements',
               d.TenderNumber+N'-financial-requirements.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-financial-requirements.pdf',
               @CellUserId,DATEADD(DAY,1,t.CreatedDate),@FinancialDocumentTypeId,
               d.TenderNumber+N' - Financial Requirements',
               N'DEMONSTRATION DATA – NOT A LIVE TENDER. Uploaded by Tender Cell for presentation.',
               N'.pdf',NULL,N'Verified',
               N'DEMO: independently verified by JE after Tender Cell document checks.',
               @JeUserId,DATEADD(DAY,4,t.CreatedDate),N'application/pdf',1,
               N'Fictional bid security, sample submission schedule, and evaluation requirements.'
        FROM dbo.Tender t
        INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
        WHERE NOT EXISTS
        (
            SELECT 1 FROM dbo.TenderDocuments existing
            WHERE existing.TenderId=t.TenderId
              AND existing.FileName=d.TenderNumber+N'-financial-requirements.pdf'
              AND existing.IsDeleted=0
        );

        INSERT INTO dbo.TenderRequirementVerificationHistory
        (
            TenderId,DocumentId,ReviewStage,VerificationStatus,ReviewerId,ReviewerRoleId,
            Remarks,ReviewedAtUtc,DocumentRevision
        )
        SELECT doc.TenderId,doc.DocumentId,review.ReviewStage,N'Verified',review.ReviewerId,
               review.ReviewerRoleId,review.Remarks,DATEADD(DAY,review.DayOffset,t.CreatedDate),
               doc.DocumentRevision
        FROM dbo.TenderDocuments doc
        INNER JOIN dbo.Tender t ON t.TenderId=doc.TenderId
        INNER JOIN @Seeds seed ON seed.TenderNumber=t.TenderNumber
        CROSS APPLY
        (
            SELECT N'TENDER_CELL' AS ReviewStage,@CellUserId AS ReviewerId,
                   @CellRoleId AS ReviewerRoleId,1 AS DayOffset,
                   N'DEMO: Tender Cell verified the fictional financial requirements document.' AS Remarks
            UNION ALL
            SELECT N'JE',@JeUserId,@JeRoleId,4,
                   N'DEMO: JE independently verified the fictional financial requirements document.'
        ) review
        WHERE doc.FileName=seed.TenderNumber+N'-financial-requirements.pdf'
          AND NOT EXISTS
          (
              SELECT 1 FROM dbo.TenderRequirementVerificationHistory existing
              WHERE existing.TenderId=doc.TenderId AND existing.DocumentId=doc.DocumentId
                AND existing.ReviewStage=review.ReviewStage
                AND existing.DocumentRevision=doc.DocumentRevision
          );

    IF EXISTS
    (
        SELECT 1
        FROM @Seeds d
        INNER JOIN dbo.Tender t ON t.TenderNumber=d.TenderNumber
        WHERE t.TrackingId<>d.TrackingId
           OR t.CurrentStatus<>N'Completed'
           OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowAssignments a
                     WHERE a.TenderId=t.TenderId AND a.IsCurrent=1)
           OR (SELECT COUNT(*) FROM dbo.TenderDocuments doc
               WHERE doc.TenderId=t.TenderId AND doc.IsDeleted=0)<6
           OR (SELECT COUNT(*) FROM dbo.FinancialBid b WHERE b.TenderId=t.TenderId)<2
           OR (SELECT COUNT(*) FROM dbo.TenderWorkflowHistory h
               WHERE h.TenderId=t.TenderId AND h.WorkflowVersion=2)<17
           OR NOT EXISTS(SELECT 1 FROM dbo.WorkOrder w WHERE w.TenderId=t.TenderId)
           OR NOT EXISTS(SELECT 1 FROM dbo.Agreement ag WHERE ag.TenderId=t.TenderId)
           OR (SELECT COUNT(*) FROM dbo.TenderGeneratedDocuments gd
               WHERE gd.TenderId=t.TenderId AND gd.DocumentKind IN (N'WorkOrder',N'Agreement',N'BOQ'))<3
           OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowStageProgress p
                     WHERE p.TenderId=t.TenderId
                       AND p.StageStatus IN (N'Pending',N'In Progress',N'Locked',N'Conditional'))
    )
        THROW 51206, 'Existing presentation demo records are incomplete; no existing record was changed.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT t.TenderId,t.TenderNumber,t.Title,d.DepartmentName,t.TenderCategory,
           t.EstimatedAmount,t.CurrentStatus,
           (SELECT COUNT(*) FROM dbo.TenderDocuments doc
            WHERE doc.TenderId=t.TenderId AND doc.IsDeleted=0) AS TenderDocuments,
           (SELECT COUNT(*) FROM dbo.FinancialBid b WHERE b.TenderId=t.TenderId) AS FinancialBids,
           (SELECT COUNT(*) FROM dbo.TenderWorkflowHistory h
            WHERE h.TenderId=t.TenderId AND h.WorkflowVersion=2) AS WorkflowEvents
    FROM @Seeds seed
    INNER JOIN dbo.Tender t ON t.TenderNumber=seed.TenderNumber
    INNER JOIN dbo.Departments d ON d.DepartmentId=t.DepartmentId
    ORDER BY t.TenderNumber;
    PRINT 'The three presentation demo tenders already exist and passed the idempotency checks.';
    RETURN;
END;

IF EXISTS(SELECT 1 FROM dbo.Tender t INNER JOIN @Seeds d ON d.TrackingId=t.TrackingId)
    THROW 51207, 'A presentation demo tracking identifier is already used by another tender.', 1;
IF EXISTS
(
    SELECT 1 FROM @Seeds d
    LEFT JOIN dbo.Departments dep ON dep.DepartmentName=d.DepartmentName AND dep.IsActive=1
    WHERE dep.DepartmentId IS NULL
)
    THROW 51208, 'One or more requested active departments are missing.', 1;
IF EXISTS
(
    SELECT 1 FROM @Seeds d
    INNER JOIN dbo.Tender t ON t.TenderNumber=d.TenderNumber
    WHERE t.TrackingId<>d.TrackingId
)
    THROW 51209, 'A presentation demo tender number is already used by another record.', 1;
IF EXISTS
(
    SELECT 1 FROM
    (
        SELECT WinningBidderRegistration AS RegistrationNo,WinningBidderName AS Name FROM @Seeds
        UNION ALL
        SELECT OtherBidderRegistration,OtherBidderName FROM @Seeds
    ) demoContractor
    LEFT JOIN dbo.Contractors c ON c.RegistrationNo=demoContractor.RegistrationNo
    WHERE c.ContractorId IS NOT NULL AND c.Name<>demoContractor.Name
)
    THROW 51210, 'A fictional bidder identifier is already used by a different contractor.', 1;

DECLARE @TenderMap TABLE
(
    TenderId int NOT NULL PRIMARY KEY,
    TenderNumber nvarchar(50) NOT NULL UNIQUE,
    DepartmentId int NOT NULL,
    CreatedAtUtc datetime2(7) NOT NULL
);
DECLARE @BidderMap TABLE
(
    TenderId int NOT NULL,
    ContractorId int NOT NULL,
    BidderName nvarchar(150) NOT NULL,
    RegistrationNo nvarchar(100) NOT NULL,
    QuotedAmount decimal(18,2) NOT NULL,
    BidRank int NOT NULL,
    PRIMARY KEY(TenderId,ContractorId)
);
DECLARE @TechnicalBidMap TABLE
(
    TenderId int NOT NULL,
    ContractorId int NOT NULL,
    TechnicalBidId int NOT NULL,
    PRIMARY KEY(TenderId,ContractorId)
);
DECLARE @TechnicalDocumentMap TABLE
(
    TenderId int NOT NULL,
    ContractorId int NOT NULL,
    TechnicalBidDocumentId int NOT NULL,
    FileName nvarchar(260) NOT NULL,
    FilePath nvarchar(400) NOT NULL,
    PRIMARY KEY(TenderId,ContractorId)
);

DECLARE @CompletedStages TABLE
(
    StageName nvarchar(160) NOT NULL PRIMARY KEY,
    RoleCode nvarchar(80) NOT NULL,
    StartOffsetMinutes int NOT NULL,
    CompleteOffsetMinutes int NOT NULL,
    StageRemarks nvarchar(2000) NOT NULL
);
INSERT INTO @CompletedStages VALUES
(N'Final_JE_SubmitTender',N'JE',0,60,N'DEMO: JE created and submitted the sample tender.'),
(N'Final_Cell_InitialTenderDocumentVerification',N'TENDER_CELL',60,4320,N'DEMO: Tender Cell uploaded, verified, and scheduled the sample documents.'),
(N'Final_JE_SecondLevelTenderDocumentVerification',N'JE',4320,5820,N'DEMO: JE completed independent document verification and forwarded the sample file.'),
(N'Final_Samiti_ApproveFinancialOpening',N'CHAIRMAN',53280,53310,N'DEMO: Nivida Samiti approved the illustrative financial bid opening.'),
(N'Final_JE_OpenFinancialBids',N'JE',54720,54780,N'DEMO: JE recorded the fictional bidder quotations and comparison.'),
(N'Final_Auditor_ApproveFinancialBids',N'DIRECTOR_AUDITOR',54780,56190,N'DEMO: Chief Audit approved the illustrative financial comparison.'),
(N'Final_JE_StartWorkOrder',N'JE',56190,57600,N'DEMO: JE prepared the sample Work Order.'),
(N'Final_JE_GenerateWorkOrder',N'JE',57600,57660,N'DEMO: JE generated the sample Work Order document.'),
(N'Final_JE_StartAgreement',N'JE',57660,59040,N'DEMO: JE prepared the sample Tender Agreement.'),
(N'Final_JE_GenerateAgreement',N'JE',59040,59070,N'DEMO: JE generated the sample Tender Agreement and final BOQ.'),
(N'Final_JE_CompleteTender',N'JE',59070,60480,N'DEMO: JE marked Work Order and Tender Agreement processing complete.');

DECLARE @Steps TABLE
(
    SequenceNumber int NOT NULL PRIMARY KEY,
    StageName nvarchar(160) NOT NULL,
    PreviousStatus nvarchar(200) NULL,
    NewStatus nvarchar(200) NOT NULL,
    ActionName nvarchar(200) NOT NULL,
    RoleCode nvarchar(80) NOT NULL,
    OffsetMinutes int NOT NULL,
    PreviousStageName nvarchar(160) NULL,
    NewStageName nvarchar(160) NULL,
    Remarks nvarchar(4000) NOT NULL
);
INSERT INTO @Steps VALUES
(1,N'Final_JE_SubmitTender',NULL,N'Draft',N'DEMO_TenderCreated',N'JE',0,NULL,N'Final_JE_SubmitTender',
 N'DEMONSTRATION DATA – NOT A LIVE TENDER. JE created the fictional tender and is its original creator.'),
(2,N'Final_JE_SubmitTender',N'Draft',N'Pending Tender Cell Verification',N'DEMO_SubmittedToTenderCell',N'JE',60,
 N'Final_JE_SubmitTender',N'Final_Cell_InitialTenderDocumentVerification',
 N'DEMO: JE submitted the sample tender to Tender Cell for document handling and publication scheduling.'),
(3,N'Final_Cell_InitialTenderDocumentVerification',N'Pending Tender Cell Verification',N'Pending Tender Cell Verification',
 N'DEMO_TenderCellDocumentsUploaded',N'TENDER_CELL',1440,
 N'Final_Cell_InitialTenderDocumentVerification',N'Final_Cell_InitialTenderDocumentVerification',
 N'DEMO: Tender Cell uploaded the Scope of Work, Technical Specifications, BOQ, Terms and Conditions, and Site/Safety Notes.'),
(4,N'Final_Cell_InitialTenderDocumentVerification',N'Pending Tender Cell Verification',N'Pending JE Document Verification',
 N'DEMO_TenderCellDocumentsVerified',N'TENDER_CELL',2880,
 N'Final_Cell_InitialTenderDocumentVerification',N'Final_JE_SecondLevelTenderDocumentVerification',
 N'DEMO: Tender Cell verified each sample tender document and recorded document-wise remarks.'),
(5,N'Final_Cell_InitialTenderDocumentVerification',N'Pending JE Document Verification',N'Pending JE Document Verification',
 N'DEMO_PublicationDatesEntered',N'TENDER_CELL',2940,
 N'Final_Cell_InitialTenderDocumentVerification',N'Final_JE_SecondLevelTenderDocumentVerification',
 N'DEMO: Tender Cell entered a 30-day publication window and sample schedule remarks.'),
(6,N'Final_Cell_InitialTenderDocumentVerification',N'Pending JE Document Verification',N'Pending JE Document Verification',
 N'DEMO_SubmittedToJE',N'TENDER_CELL',4380,
 N'Final_Cell_InitialTenderDocumentVerification',N'Final_JE_SecondLevelTenderDocumentVerification',
 N'DEMO: Tender Cell transferred the completed document package to JE.'),
(7,N'Final_JE_SecondLevelTenderDocumentVerification',N'Pending JE Document Verification',N'Pending JE Document Verification',
 N'DEMO_JESecondLevelVerificationCompleted',N'JE',5760,
 N'Final_JE_SecondLevelTenderDocumentVerification',N'Final_JE_SecondLevelTenderDocumentVerification',
 N'DEMO: JE independently verified the documents and confirmed completeness.'),
(8,N'Final_JE_SecondLevelTenderDocumentVerification',N'Pending JE Document Verification',N'Financial Bid Opening Approval Pending',
 N'DEMO_SubmittedToNividaSamiti',N'JE',5820,
 N'Final_JE_SecondLevelTenderDocumentVerification',N'Final_Samiti_ApproveFinancialOpening',
 N'DEMO: JE submitted the verified sample tender for Nivida Samiti financial-opening approval.'),
(9,N'Final_Samiti_ApproveFinancialOpening',N'Financial Bid Opening Approval Pending',N'Financial Bid Opening Approved',
 N'DEMO_FinancialBidOpeningApproved',N'CHAIRMAN',53280,
 N'Final_Samiti_ApproveFinancialOpening',N'Final_JE_OpenFinancialBids',
 N'DEMO: Nivida Samiti approved the sample financial bid opening with recorded remarks.'),
(10,N'Final_Samiti_ApproveFinancialOpening',N'Financial Bid Opening Approved',N'Financial Bid Opening Approved',
 N'DEMO_ReturnedToJEForFinancialEntry',N'CHAIRMAN',53310,
 N'Final_Samiti_ApproveFinancialOpening',N'Final_JE_OpenFinancialBids',
 N'DEMO: Following approval, the application returned to JE for financial data entry; no pending Samiti assignment remains.'),
(11,N'Final_JE_OpenFinancialBids',N'Financial Bid Opening Approved',N'Financial Bid Opening Approved',
 N'DEMO_FinancialBidDataEntered',N'JE',54720,
 N'Final_JE_OpenFinancialBids',N'Final_JE_OpenFinancialBids',
 N'DEMO: JE recorded two fictional bidder quotations and generated a financial comparison.'),
(12,N'Final_JE_OpenFinancialBids',N'Financial Bid Opening Approved',N'Final Financial Approval Pending',
 N'DEMO_SubmittedToChiefAudit',N'JE',54780,
 N'Final_JE_OpenFinancialBids',N'Final_Auditor_ApproveFinancialBids',
 N'DEMO: JE submitted the fictional financial comparison for Chief Audit review.'),
(13,N'Final_Auditor_ApproveFinancialBids',N'Final Financial Approval Pending',N'Final Financial Approval Completed',
 N'DEMO_ChiefAuditApprovalCompleted',N'DIRECTOR_AUDITOR',56160,
 N'Final_Auditor_ApproveFinancialBids',N'Final_JE_StartWorkOrder',
 N'DEMO: Chief Audit approved the selected illustrative bid and recorded approval remarks.'),
(14,N'Final_Auditor_ApproveFinancialBids',N'Final Financial Approval Completed',N'Final Financial Approval Completed',
 N'DEMO_ReturnedToJEForFinalProcessing',N'DIRECTOR_AUDITOR',56190,
 N'Final_Auditor_ApproveFinancialBids',N'Final_JE_StartWorkOrder',
 N'DEMO: Following approval, the application returned to JE for Work Order and Agreement processing.'),
(15,N'Final_JE_GenerateWorkOrder',N'Final Financial Approval Completed',N'Work Order Generated',
 N'DEMO_WorkOrderCreatedAndIssued',N'JE',57600,
 N'Final_JE_StartWorkOrder',N'Final_JE_GenerateWorkOrder',
 N'DEMO: JE created the sample Work Order record and linked its specimen PDF.'),
(16,N'Final_JE_GenerateAgreement',N'Work Order Generated',N'Tender Agreement Generated',
 N'DEMO_TenderAgreementCompleted',N'JE',59040,
 N'Final_JE_StartAgreement',N'Final_JE_GenerateAgreement',
 N'DEMO: JE completed the sample Tender Agreement and linked its specimen PDF.'),
(17,N'Final_JE_CompleteTender',N'Tender Agreement Generated',N'Completed',
 N'DEMO_TenderMarkedCompleted',N'JE',60480,
 N'Final_JE_GenerateAgreement',N'Final_JE_CompleteTender',
 N'DEMONSTRATION DATA – NOT A LIVE TENDER. Tender marked Completed – Work Order & Tender Agreement Issued.');

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Contractors
    (
        Name,RegistrationNo,Address,ContactNo,Email,UserId,IsActive,CreatedDate,
        ContactPersonName,City,State,PinCode,GSTNumber,PANNumber,CompanyType
    )
    SELECT bidders.Name,bidders.RegistrationNo,N'DEMONSTRATION ONLY',NULL,NULL,NULL,1,@Now,
           NULL,N'Solapur (Demo)',N'Maharashtra',NULL,NULL,NULL,N'Demo Organization'
    FROM
    (
        SELECT WinningBidderName AS Name,WinningBidderRegistration AS RegistrationNo FROM @Seeds
        UNION ALL
        SELECT OtherBidderName,OtherBidderRegistration FROM @Seeds
    ) bidders
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.Contractors existing
        WHERE existing.RegistrationNo=bidders.RegistrationNo
    );

    INSERT INTO dbo.Tender
    (
        TenderNumber,TrackingId,Title,Description,DepartmentId,EstimatedAmount,TenderType,
        CurrentStatus,SubmissionStartDate,SubmissionDeadline,PublicationDate,CreationToken,
        CreatedBy,CreatedDate,ModifiedBy,ModifiedDate,IsDeleted,TenderCategory,WorkflowVersion,
        BudgetInformation,TechnicalSanctionNumber,TechnicalSanctionAuthority,TechnicalSanctionDate,
        PreBidMeetingUtc,PreBidLocation,PreBidDetails,TechnicalBidOpeningScheduledUtc,
        EligibilityCriteria,FinancialYear,EMDAmount,TenderDocumentFee,ProcessingFee,
        PublicationScheduledUtc,FinancialBidOpeningScheduledUtc,TenderCategoryId,TenderMethod,
        WizardCurrentStep,WizardCompletedStepsMask
    )
    SELECT d.TenderNumber,d.TrackingId,d.Title,d.Description,dep.DepartmentId,d.EstimatedAmount,
           N'Online',N'Completed',DATEADD(DAY,6,created.CreatedAtUtc),DATEADD(DAY,36,created.CreatedAtUtc),
           DATEADD(DAY,6,created.CreatedAtUtc),NEWID(),@JeUserId,created.CreatedAtUtc,
           @JeUserId,DATEADD(DAY,42,created.CreatedAtUtc),0,N'30 Days',2,
           N'DEMONSTRATION DATA – NOT A LIVE TENDER. Fictional planning allocation.',
           N'DEMO-TS-' + RIGHT(d.TenderNumber,3),N'DEMO Municipal Engineer',
           CONVERT(date,DATEADD(DAY,-2,created.CreatedAtUtc)),
           DATEADD(DAY,10,created.CreatedAtUtc),N'DEMO project site',
           N'Fictional pre-bid information for presentation only.',
           DATEADD(DAY,38,created.CreatedAtUtc),
           N'Fictional eligibility conditions; verify all real requirements before procurement.',
           @FinancialYear,CONVERT(decimal(18,2),d.EstimatedAmount*0.02),500.00,100.00,
           DATEADD(DAY,6,created.CreatedAtUtc),DATEADD(DAY,38,created.CreatedAtUtc),
           @TenderTypeId,N'Online',0,127
    FROM @Seeds d
    INNER JOIN dbo.Departments dep ON dep.DepartmentName=d.DepartmentName AND dep.IsActive=1
    CROSS APPLY (SELECT DATEADD(MINUTE,d.DemoNumber*15,@BaseCreatedUtc) AS CreatedAtUtc) created;

    INSERT INTO @TenderMap(TenderId,TenderNumber,DepartmentId,CreatedAtUtc)
    SELECT t.TenderId,t.TenderNumber,t.DepartmentId,t.CreatedDate
    FROM dbo.Tender t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber;

    INSERT INTO dbo.TenderRequirements
    (
        TenderId,ScopeOfWork,TechnicalRequirements,FinancialRequirements,AdditionalConditions,
        TermsAndConditions,CreatedBy,CreatedAtUtc,ModifiedBy,ModifiedAtUtc
    )
    SELECT t.TenderId,
           N'DEMONSTRATION ONLY. Complete the fictional scope, maintain safe public access, document inspections, and provide completion evidence.',
           N'DEMONSTRATION ONLY. Follow the sample material, testing, quality, and safety requirements in the attached technical specification.',
           N'DEMONSTRATION ONLY. All estimates, bidder quotations, fees, and award values are fictional.',
           N'DEMONSTRATION DATA – NOT A LIVE TENDER. Confirm location, quantities, approvals, and permits before any real procurement.',
           N'Specimen terms only. No offer, award, payment, or contractual obligation is created by these records.',
           @JeUserId,t.CreatedAtUtc,@JeUserId,t.CreatedAtUtc
    FROM @TenderMap t;

    INSERT INTO dbo.BOQ(TenderId,ItemName,Description,Quantity,Unit,Rate,CreatedDate)
    SELECT t.TenderId,items.ItemName,items.Description,items.Quantity,items.Unit,items.Rate,t.CreatedAtUtc
    FROM @TenderMap t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
    CROSS APPLY
    (
        SELECT N'Pavement resurfacing',N'DEMO asphalt resurfacing quantity.',CONVERT(decimal(18,2),2500),N'Square metre',CONVERT(decimal(18,2),1800.00) WHERE d.DemoNumber=1
        UNION ALL SELECT N'Footpath and kerb renewal',N'DEMO footpath and kerb quantity.',1000,N'Metre',1850.00 WHERE d.DemoNumber=1
        UNION ALL SELECT N'Drainage tie-ins and reinstatement',N'DEMO drainage tie-in quantity.',1000,N'Metre',1500.00 WHERE d.DemoNumber=1
        UNION ALL SELECT N'Pressure pipeline supply and laying',N'DEMO distribution pipeline quantity.',1800,N'Metre',2100.00 WHERE d.DemoNumber=2
        UNION ALL SELECT N'Isolation valves and chambers',N'DEMO isolation valve quantity.',12,N'Each',55000.00 WHERE d.DemoNumber=2
        UNION ALL SELECT N'Demonstration service connections',N'DEMO service connection quantity.',24,N'Each',82500.00 WHERE d.DemoNumber=2
        UNION ALL SELECT N'Road patch repairs',N'DEMO pavement repair quantity.',1500,N'Square metre',1800.00 WHERE d.DemoNumber=3
        UNION ALL SELECT N'Drain lining repairs',N'DEMO drain lining quantity.',600,N'Metre',2200.00 WHERE d.DemoNumber=3
        UNION ALL SELECT N'Inlet repairs',N'DEMO inlet repair quantity.',10,N'Each',85500.00 WHERE d.DemoNumber=3
    ) items(ItemName,Description,Quantity,Unit,Rate);

    INSERT INTO dbo.TenderDocuments
    (
        TenderId,DocumentType,FileName,FilePath,UploadedBy,UploadedDate,DocumentTypeId,
        DocumentName,Remarks,FileExtension,FileSizeBytes,VerificationStatus,VerificationRemarks,
        VerifiedBy,VerifiedAtUtc,MimeType,DocumentRevision,DocumentDescription
    )
    SELECT t.TenderId,documents.DocumentType,documents.FileName,documents.FilePath,
           @CellUserId,DATEADD(DAY,1,t.CreatedAtUtc),documents.DocumentTypeId,
           d.TenderNumber+N' - '+documents.DocumentTitle,
           N'DEMONSTRATION DATA – NOT A LIVE TENDER. Uploaded by Tender Cell for presentation.',
           N'.pdf',NULL,N'Verified',
           N'DEMO: independently verified by JE after Tender Cell document checks.',
           @JeUserId,DATEADD(DAY,4,t.CreatedAtUtc),N'application/pdf',1,
           documents.Description
    FROM @TenderMap t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
    CROSS APPLY
    (
        SELECT N'Scope of Work' AS DocumentType,N'Scope of Work' AS DocumentTitle,
               d.TenderNumber+N'-scope-of-work.pdf' AS FileName,
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-scope-of-work.pdf' AS FilePath,
               @ScopeDocumentTypeId AS DocumentTypeId,
               N'Fictional scope, work limits, and completion requirements.' AS Description
        UNION ALL SELECT N'Technical Requirements',N'Technical Specifications',
               d.TenderNumber+N'-technical-specifications.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-technical-specifications.pdf',
               @TechnicalDocumentTypeId,N'Fictional material, quality, inspection, and safety requirements.'
        UNION ALL SELECT N'Financial Requirements',N'Financial Requirements',
               d.TenderNumber+N'-financial-requirements.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-financial-requirements.pdf',
               @FinancialDocumentTypeId,N'Fictional bid security, submission schedule, and evaluation requirements.'
        UNION ALL SELECT N'BOQ',N'Bill of Quantities',
               d.TenderNumber+N'-bill-of-quantities.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-bill-of-quantities.pdf',
               NULL,N'Illustrative line items and quantities; not an approved municipal estimate.'
        UNION ALL SELECT N'Tender Terms and Conditions',N'Tender Terms and Conditions',
               d.TenderNumber+N'-tender-terms.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-tender-terms.pdf',
               NULL,N'Specimen terms for presentation only; no legal or procurement effect.'
        UNION ALL SELECT N'Site and Safety Notes',N'Site and Safety Notes',
               d.TenderNumber+N'-site-safety-notes.pdf',
               N'Uploads/presentation-demo/'+d.TenderNumber+N'/'+d.TenderNumber+N'-site-safety-notes.pdf',
               NULL,N'Fictional site description and sample public-safety controls.'
    ) documents;

    INSERT INTO dbo.TenderRequirementVerificationHistory
    (
        TenderId,DocumentId,ReviewStage,VerificationStatus,ReviewerId,ReviewerRoleId,
        Remarks,ReviewedAtUtc,DocumentRevision
    )
    SELECT doc.TenderId,doc.DocumentId,review.ReviewStage,N'Verified',review.ReviewerId,
           review.ReviewerRoleId,review.Remarks,DATEADD(DAY,review.DayOffset,t.CreatedAtUtc),
           doc.DocumentRevision
    FROM dbo.TenderDocuments doc
    INNER JOIN @TenderMap t ON t.TenderId=doc.TenderId
    CROSS APPLY
    (
        SELECT N'TENDER_CELL' AS ReviewStage,@CellUserId AS ReviewerId,
               @CellRoleId AS ReviewerRoleId,1 AS DayOffset,
               N'DEMO: Tender Cell checked document identity, scope alignment, and sample completeness.' AS Remarks
        UNION ALL
        SELECT N'JE',@JeUserId,@JeRoleId,4,
               N'DEMO: JE independently confirmed the document version and workflow readiness.'
    ) review
    WHERE doc.IsDeleted=0;

    INSERT INTO dbo.TenderAdministrativeApprovals
    (
        TenderId,ApprovalType,IsApproved,ApprovalReferenceNumber,ApprovalDate,ModifiedBy,ModifiedAtUtc
    )
    SELECT t.TenderId,approval.ApprovalType,1,
           N'DEMO-' + RIGHT(t.TenderNumber,3) + N'-' + approval.ApprovalType,
           CONVERT(date,DATEADD(DAY,-2,t.CreatedAtUtc)),@JeUserId,t.CreatedAtUtc
    FROM @TenderMap t
    CROSS APPLY
    (
        SELECT N'Administrative' AS ApprovalType
        UNION ALL SELECT N'TechnicalSanction'
        UNION ALL SELECT N'GeneralBody'
        UNION ALL SELECT N'DPDC'
    ) approval;

    INSERT INTO dbo.TenderPublicationSchedule
    (
        TenderId,PublicationStartUtc,OriginalClosingUtc,CurrentClosingUtc,
        PublicationPeriodDays,Remarks,ApprovedBy,ApprovedAtUtc,ModifiedAtUtc
    )
    SELECT t.TenderId,DATEADD(DAY,6,t.CreatedAtUtc),DATEADD(DAY,36,t.CreatedAtUtc),
           DATEADD(DAY,36,t.CreatedAtUtc),30,
           N'DEMO: Tender Cell entered a fictional 30-day publication schedule; not a live notice.',
           @CellUserId,DATEADD(DAY,3,t.CreatedAtUtc),DATEADD(DAY,3,t.CreatedAtUtc)
    FROM @TenderMap t;

    INSERT INTO dbo.TenderImportantDateHistory
        (TenderId,FieldName,PreviousValue,NewValue,ModifiedBy,ModifiedAtUtc)
    SELECT t.TenderId,dateValue.FieldName,NULL,
           CONVERT(nvarchar(33),dateValue.DateValue,127),@CellUserId,DATEADD(DAY,3,t.CreatedAtUtc)
    FROM @TenderMap t
    CROSS APPLY
    (
        SELECT N'PublicationStartUtc' AS FieldName,DATEADD(DAY,6,t.CreatedAtUtc) AS DateValue
        UNION ALL SELECT N'OriginalClosingUtc',DATEADD(DAY,36,t.CreatedAtUtc)
        UNION ALL SELECT N'CurrentClosingUtc',DATEADD(DAY,36,t.CreatedAtUtc)
    ) dateValue;

    INSERT INTO dbo.TenderRequiredBidDocuments
    (
        TenderId,DocumentType,CreatedBy,CreatedAtUtc,Description,IsMandatory,AllowedExtensions,MaxFileSizeBytes
    )
    SELECT t.TenderId,N'Business Registration',@JeUserId,t.CreatedAtUtc,
           N'Fictional organization profile for demonstration; no personal or real registration data.',
           1,N'pdf',2097152
    FROM @TenderMap t;

    INSERT INTO @BidderMap(TenderId,ContractorId,BidderName,RegistrationNo,QuotedAmount,BidRank)
    SELECT t.TenderId,c.ContractorId,bidders.BidderName,bidders.RegistrationNo,
           bidders.QuotedAmount,bidders.BidRank
    FROM @TenderMap t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
    CROSS APPLY
    (
        SELECT d.WinningBidderName AS BidderName,d.WinningBidderRegistration AS RegistrationNo,
               d.WinningBidAmount AS QuotedAmount,1 AS BidRank
        UNION ALL
        SELECT d.OtherBidderName,d.OtherBidderRegistration,d.OtherBidAmount,2
    ) bidders
    INNER JOIN dbo.Contractors c ON c.RegistrationNo=bidders.RegistrationNo;

    INSERT INTO dbo.TechnicalBid
    (
        TenderId,ContractorId,DocumentPath,Status,Remarks,SubmittedDate,TermsAcceptedAt,TermsVersion
    )
    SELECT b.TenderId,b.ContractorId,
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-bidder-'+
               RIGHT(b.RegistrationNo,3)+N'-registration.pdf',
           N'Submitted',N'DEMO: fictional bidder submission; no actual contractor identity.',
           DATEADD(DAY,36,t.CreatedAtUtc),DATEADD(DAY,36,t.CreatedAtUtc),N'DEMO-SMC-v1'
    FROM @BidderMap b
    INNER JOIN @TenderMap t ON t.TenderId=b.TenderId;

    INSERT INTO @TechnicalBidMap(TenderId,ContractorId,TechnicalBidId)
    SELECT b.TenderId,b.ContractorId,tb.TechnicalBidId
    FROM @BidderMap b
    INNER JOIN dbo.TechnicalBid tb
        ON tb.TenderId=b.TenderId AND tb.ContractorId=b.ContractorId;

    INSERT INTO dbo.TechnicalBidDocuments
        (TechnicalBidId,FileName,FilePath,DocumentType,UploadedDate,UploadedBy)
    SELECT tb.TechnicalBidId,
           t.TenderNumber+N'-bidder-'+RIGHT(b.RegistrationNo,3)+N'-registration.pdf',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-bidder-'+
               RIGHT(b.RegistrationNo,3)+N'-registration.pdf',
           N'Business Registration',DATEADD(DAY,36,t.CreatedAtUtc),NULL
    FROM @BidderMap b
    INNER JOIN @TenderMap t ON t.TenderId=b.TenderId
    INNER JOIN @TechnicalBidMap tb ON tb.TenderId=b.TenderId AND tb.ContractorId=b.ContractorId;

    INSERT INTO @TechnicalDocumentMap(TenderId,ContractorId,TechnicalBidDocumentId,FileName,FilePath)
    SELECT b.TenderId,b.ContractorId,d.TechnicalBidDocumentId,d.FileName,d.FilePath
    FROM @BidderMap b
    INNER JOIN @TechnicalBidMap tb ON tb.TenderId=b.TenderId AND tb.ContractorId=b.ContractorId
    INNER JOIN dbo.TechnicalBidDocuments d ON d.TechnicalBidId=tb.TechnicalBidId;

    INSERT INTO dbo.TenderDocumentVerificationHistory
    (
        TenderId,ContractorId,TechnicalBidDocumentId,FileName,FilePath,DocumentType,
        ReviewStage,VerificationStatus,ReviewerId,ReviewerRoleId,Remarks,ReviewedAtUtc
    )
    SELECT d.TenderId,d.ContractorId,d.TechnicalBidDocumentId,d.FileName,d.FilePath,
           N'Business Registration',review.ReviewStage,N'Verified',review.ReviewerId,
           review.ReviewerRoleId,review.Remarks,DATEADD(DAY,review.DayOffset,t.CreatedAtUtc)
    FROM @TechnicalDocumentMap d
    INNER JOIN @TenderMap t ON t.TenderId=d.TenderId
    CROSS APPLY
    (
        SELECT N'Primary' AS ReviewStage,@JeUserId AS ReviewerId,@JeRoleId AS ReviewerRoleId,
               37 AS DayOffset,N'DEMO: JE verified the fictional organization profile.' AS Remarks
        UNION ALL
        SELECT N'Secondary',@CellUserId,@CellRoleId,37,
               N'DEMO: Tender Cell completed the second-level bidder document check.'
    ) review;

    INSERT INTO dbo.TenderVerificationReviews
    (
        TenderId,ContractorId,ReviewStage,Decision,ReviewerId,ReviewerRoleId,Remarks,ReviewedAtUtc
    )
    SELECT b.TenderId,b.ContractorId,review.ReviewStage,N'Approved',review.ReviewerId,
           review.ReviewerRoleId,review.Remarks,DATEADD(DAY,37,t.CreatedAtUtc)
    FROM @BidderMap b
    INNER JOIN @TenderMap t ON t.TenderId=b.TenderId
    CROSS APPLY
    (
        SELECT N'Primary' AS ReviewStage,@JeUserId AS ReviewerId,@JeRoleId AS ReviewerRoleId,
               N'DEMO: JE approved the fictional technical submission.' AS Remarks
        UNION ALL
        SELECT N'Secondary',@CellUserId,@CellRoleId,
               N'DEMO: Tender Cell approved the fictional bidder eligibility review.'
    ) review;

    INSERT INTO dbo.FinancialBid(TenderId,ContractorId,BidAmount,Rank,Status,SubmittedDate)
    SELECT b.TenderId,b.ContractorId,b.QuotedAmount,b.BidRank,N'Submitted',
           DATEADD(DAY,38,t.CreatedAtUtc)
    FROM @BidderMap b
    INNER JOIN @TenderMap t ON t.TenderId=b.TenderId;

    INSERT INTO dbo.TenderFinancialBidOpening
        (TenderId,ActualOpeningUtc,OpenedBy,OpeningRemarks,OpeningStatus)
    SELECT t.TenderId,DATEADD(DAY,37,t.CreatedAtUtc),@JeUserId,
           N'DEMO: actual sample financial bid opening recorded after Nivida Samiti approval.',N'Opened'
    FROM @TenderMap t;

    INSERT INTO dbo.TenderFinancialBidOpeningDetails
        (FinancialBidOpeningId,FinancialBidId,QuotedAmount,Remarks)
    SELECT opening.FinancialBidOpeningId,bid.FinancialBidId,bid.BidAmount,
           N'DEMO: fictional quotation; included in sample financial comparison.'
    FROM @TenderMap t
    INNER JOIN dbo.TenderFinancialBidOpening opening ON opening.TenderId=t.TenderId
    INNER JOIN dbo.FinancialBid bid ON bid.TenderId=t.TenderId;

    INSERT INTO dbo.TenderFinancialApprovals
    (
        TenderId,Decision,ApprovedAmount,ApprovedBy,ApprovedAtUtc,Remarks,
        SupportingDocumentPath,SelectedFinancialBidId
    )
    SELECT t.TenderId,N'Approved',winning.BidAmount,@AuditUserId,DATEADD(DAY,39,t.CreatedAtUtc),
           N'DEMO: Chief Audit approved the lowest responsive fictional quotation for presentation only.',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-financial-bid-comparison.pdf',
           winning.FinancialBidId
    FROM @TenderMap t
    INNER JOIN dbo.FinancialBid winning ON winning.TenderId=t.TenderId AND winning.Rank=1;

    INSERT INTO dbo.TenderFinancialBidDocuments
        (FinancialBidId,FileName,FilePath,UploadedBy,UploadedAtUtc)
    SELECT winning.FinancialBidId,
           t.TenderNumber+N'-financial-bid-comparison.pdf',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-financial-bid-comparison.pdf',
           @JeUserId,DATEADD(DAY,38,t.CreatedAtUtc)
    FROM @TenderMap t
    INNER JOIN dbo.FinancialBid winning ON winning.TenderId=t.TenderId AND winning.Rank=1;

    INSERT INTO dbo.WorkOrder
    (
        TenderId,ContractorId,OrderNo,IssueDate,Amount,WorkDescription,
        TermsAndConditions,AuthorizedSignatory,CreatedDate
    )
    SELECT t.TenderId,winning.ContractorId,d.WorkOrderNumber,DATEADD(DAY,40,t.CreatedAtUtc),
           winning.BidAmount,
           N'DEMO specimen: '+d.Title,
           N'DEMONSTRATION DATA – NOT A LIVE TENDER. No genuine work order or payment obligation.',
           N'DEMO Municipal Engineer (fictional)',DATEADD(DAY,40,t.CreatedAtUtc)
    FROM @TenderMap t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
    INNER JOIN dbo.FinancialBid winning ON winning.TenderId=t.TenderId AND winning.Rank=1;

    INSERT INTO dbo.Agreement
    (
        TenderId,ContractorId,AgreementNo,AgreementDate,DocumentPath,ApprovedAmount,
        TermsAndConditions,CreatedDate
    )
    SELECT t.TenderId,winning.ContractorId,d.AgreementNumber,DATEADD(DAY,41,t.CreatedAtUtc),
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-tender-agreement.pdf',
           winning.BidAmount,
           N'DEMONSTRATION DATA – NOT A LIVE TENDER. Specimen agreement only; not executed and has no legal effect.',
           DATEADD(DAY,41,t.CreatedAtUtc)
    FROM @TenderMap t
    INNER JOIN @Seeds d ON d.TenderNumber=t.TenderNumber
    INNER JOIN dbo.FinancialBid winning ON winning.TenderId=t.TenderId AND winning.Rank=1;

    INSERT INTO dbo.TenderGeneratedDocuments
    (
        TenderId,WorkOrderId,AgreementId,DocumentKind,VersionNumber,FileName,FilePath,GeneratedBy,GeneratedAtUtc
    )
    SELECT t.TenderId,w.WorkOrderId,NULL,N'WorkOrder',1,
           t.TenderNumber+N'-work-order.pdf',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-work-order.pdf',
           @JeUserId,DATEADD(DAY,40,t.CreatedAtUtc)
    FROM @TenderMap t
    INNER JOIN dbo.WorkOrder w ON w.TenderId=t.TenderId;

    INSERT INTO dbo.TenderGeneratedDocuments
    (
        TenderId,WorkOrderId,AgreementId,DocumentKind,VersionNumber,FileName,FilePath,GeneratedBy,GeneratedAtUtc
    )
    SELECT t.TenderId,NULL,a.AgreementId,N'Agreement',1,
           t.TenderNumber+N'-tender-agreement.pdf',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-tender-agreement.pdf',
           @JeUserId,DATEADD(DAY,41,t.CreatedAtUtc)
    FROM @TenderMap t
    INNER JOIN dbo.Agreement a ON a.TenderId=t.TenderId;

    INSERT INTO dbo.TenderGeneratedDocuments
    (
        TenderId,WorkOrderId,AgreementId,DocumentKind,VersionNumber,FileName,FilePath,GeneratedBy,GeneratedAtUtc
    )
    SELECT t.TenderId,NULL,NULL,N'BOQ',1,
           t.TenderNumber+N'-final-boq.pdf',
           N'Uploads/presentation-demo/'+t.TenderNumber+N'/'+t.TenderNumber+N'-final-boq.pdf',
           @JeUserId,DATEADD(DAY,41,t.CreatedAtUtc)
    FROM @TenderMap t;

    INSERT INTO dbo.TenderWorkflowStageProgress
    (
        TenderId,StageId,StageStatus,StartedAtUtc,CompletedAtUtc,AssignedUserId,Remarks,UpdatedAtUtc
    )
    SELECT t.TenderId,s.StageId,
           CASE WHEN completed.StageName IS NULL THEN N'Not Applicable' ELSE N'Completed' END,
           CASE WHEN completed.StageName IS NULL THEN NULL
                ELSE DATEADD(MINUTE,completed.StartOffsetMinutes,t.CreatedAtUtc) END,
           CASE WHEN completed.StageName IS NULL THEN NULL
                ELSE DATEADD(MINUTE,completed.CompleteOffsetMinutes,t.CreatedAtUtc) END,
           actor.UserId,
           CASE WHEN completed.StageName IS NULL
                THEN N'DEMO: this conditional or legacy stage is not applicable to the completed presentation route.'
                ELSE completed.StageRemarks END,
           CASE WHEN completed.StageName IS NULL THEN DATEADD(DAY,42,t.CreatedAtUtc)
                ELSE DATEADD(MINUTE,completed.CompleteOffsetMinutes,t.CreatedAtUtc) END
    FROM @TenderMap t
    INNER JOIN dbo.WorkflowStages s ON s.WorkflowVersion=2 AND s.IsActive=1
    LEFT JOIN @CompletedStages completed ON completed.StageName=s.StageName
    LEFT JOIN dbo.Roles stageRole ON stageRole.RoleCode=completed.RoleCode AND stageRole.IsActive=1
    LEFT JOIN dbo.Users actor ON actor.RoleId=stageRole.RoleId AND actor.IsActive=1;

    INSERT INTO dbo.TenderWorkflowAssignments
    (
        TenderId,ShortfallId,StageId,AssignedRoleId,AssignedUserId,DepartmentId,
        AssignedAtUtc,CompletedAtUtc,IsCurrent
    )
    SELECT t.TenderId,NULL,s.StageId,r.RoleId,actor.UserId,t.DepartmentId,
           DATEADD(MINUTE,completed.StartOffsetMinutes,t.CreatedAtUtc),
           DATEADD(MINUTE,completed.CompleteOffsetMinutes,t.CreatedAtUtc),0
    FROM @TenderMap t
    INNER JOIN @CompletedStages completed ON 1=1
    INNER JOIN dbo.WorkflowStages s
        ON s.WorkflowVersion=2 AND s.IsActive=1 AND s.StageName=completed.StageName
    INNER JOIN dbo.Roles r ON r.RoleCode=completed.RoleCode AND r.IsActive=1
    INNER JOIN dbo.Users actor ON actor.RoleId=r.RoleId AND actor.IsActive=1;

    INSERT INTO dbo.TenderWorkflowHistory
    (
        TenderId,WorkflowVersion,StageId,PreviousStatus,NewStatus,ActionName,UserId,RoleId,
        DepartmentId,ActionAtUtc,Remarks,ActorRoleCode,PreviousStageName,NewStageName
    )
    SELECT t.TenderId,2,s.StageId,step.PreviousStatus,step.NewStatus,step.ActionName,
           actor.UserId,r.RoleId,t.DepartmentId,
           DATEADD(MINUTE,step.OffsetMinutes,t.CreatedAtUtc),step.Remarks,step.RoleCode,
           step.PreviousStageName,step.NewStageName
    FROM @TenderMap t
    INNER JOIN @Steps step ON 1=1
    INNER JOIN dbo.WorkflowStages s
        ON s.WorkflowVersion=2 AND s.IsActive=1 AND s.StageName=step.StageName
    INNER JOIN dbo.Roles r ON r.RoleCode=step.RoleCode AND r.IsActive=1
    INNER JOIN dbo.Users actor ON actor.RoleId=r.RoleId AND actor.IsActive=1;

    UPDATE t
    SET ModifiedBy=@JeUserId,
        ModifiedDate=DATEADD(DAY,42,m.CreatedAtUtc),
        CurrentStatus=N'Completed'
    FROM dbo.Tender t
    INNER JOIN @TenderMap m ON m.TenderId=t.TenderId;

    IF EXISTS
    (
        SELECT 1
        FROM @TenderMap t
        WHERE (SELECT COUNT(*) FROM dbo.TenderDocuments d
               WHERE d.TenderId=t.TenderId AND d.IsDeleted=0)<>6
           OR (SELECT COUNT(*) FROM dbo.FinancialBid b WHERE b.TenderId=t.TenderId)<>2
           OR (SELECT COUNT(*) FROM dbo.TenderWorkflowHistory h
               WHERE h.TenderId=t.TenderId AND h.WorkflowVersion=2)<>17
           OR (SELECT COUNT(*) FROM dbo.TenderWorkflowStageProgress p
               WHERE p.TenderId=t.TenderId AND p.StageStatus IN (N'Pending',N'In Progress',N'Locked',N'Conditional'))<>0
           OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowAssignments a
                     WHERE a.TenderId=t.TenderId AND a.IsCurrent=1)
           OR NOT EXISTS(SELECT 1 FROM dbo.WorkOrder w WHERE w.TenderId=t.TenderId)
           OR NOT EXISTS(SELECT 1 FROM dbo.Agreement a WHERE a.TenderId=t.TenderId)
           OR (SELECT COUNT(*) FROM dbo.TenderGeneratedDocuments d
               WHERE d.TenderId=t.TenderId AND d.DocumentKind IN (N'WorkOrder',N'Agreement',N'BOQ'))<>3
    )
        THROW 51211, 'Presentation demo validation failed; the entire SQL seed has been rolled back.', 1;

    COMMIT TRANSACTION;

    SELECT t.TenderId,t.TenderNumber,t.Title,dep.DepartmentName,t.TenderCategory,
           t.EstimatedAmount,t.CurrentStatus,
           (SELECT COUNT(*) FROM dbo.TenderDocuments doc
            WHERE doc.TenderId=t.TenderId AND doc.IsDeleted=0) AS TenderDocuments,
           (SELECT COUNT(*) FROM dbo.FinancialBid b WHERE b.TenderId=t.TenderId) AS FinancialBids,
           (SELECT COUNT(*) FROM dbo.TenderWorkflowHistory h
            WHERE h.TenderId=t.TenderId AND h.WorkflowVersion=2) AS WorkflowEvents
    FROM @Seeds seed
    INNER JOIN dbo.Tender t ON t.TenderNumber=seed.TenderNumber
    INNER JOIN dbo.Departments dep ON dep.DepartmentId=t.DepartmentId
    ORDER BY t.TenderNumber;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
