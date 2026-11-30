using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web;
using System.Web.UI.WebControls;
using DepartmentModule.Helpers;

namespace DepartmentModule.Pages
{
    public partial class TenderDetails : ModulePage
    {
        private sealed class UploadedTenderDocumentFile
        {
            public HttpPostedFile PostedFile;
            public string OriginalName;
            public string Extension;
            public long SizeBytes;
            public string FullPath;
            public string RelativePath;
        }

        protected override bool RequiresAuthentication
        {
            get { return false; }
        }

        protected Literal PageTitle, TenderTitle, TenderNumber, DepartmentName, Description, EligibilityCriteria,
            TenderType, TenderCategory, EstimatedAmount, TenderSubcategory, FinancialYear,
            EMDAmount, TenderDocumentFee, ProcessingFee;
        protected Literal PublicationDate, SubmissionStartDate, SubmissionDeadline, CreatedBy, CreatedDate,
            CurrentStatus, Message, ApplicationMessage, PublicationPeriod, ExtensionCount,
            PublicationScheduledDate, TechnicalBidOpeningDate, FinancialBidOpeningDate,
            PreBidMeetingDate, PreBidLocation, PreBidDetails,
            ScopeOfWork, TechnicalRequirements, FinancialRequirements, AdditionalConditions, TermsAndConditions;
        protected Literal ScopeOfWorkPreview, TechnicalRequirementsPreview, FinancialRequirementsPreview,
            AdditionalConditionsPreview, TermsAndConditionsPreview;
        protected Literal GisLocationName, GisLatitude, GisLongitude, GisSelectedArea,
            GisBoundaryCoordinatesText, GisBoundaryStartText, GisBoundaryEndText, GisBoundaryLineGeometryText,
            DocumentWorkspaceStatus, BoqWorkspaceStatus, GisWorkspaceStatus, WorkspaceTenderNumber,
            WorkspaceTenderTitle, WorkspaceDepartment, WorkspaceStage, WorkspaceStatus,
            CurrentAssignmentSummary, BudgetOpinionStatus, BoqSectionStatus;
        protected HiddenField GisMapGeometryJson;
        protected Literal DocumentShortfallSummary;
        protected GridView BoqGrid, DocumentsGrid, HistoryGrid, ApplicationRequirementsGrid,
            RevisionHistoryGrid, DocumentVersionHistoryGrid, FinalFinancialBidsGrid, FinalDocumentsGrid;
        protected GridView BudgetOpinionsGrid;
        protected Repeater WorkflowTimeline;
        protected Literal TrackerCurrentStage;
        protected Panel AddBoqPanel, UploadPanel, AuthenticatedWorkflowPanel, EligibilityCriteriaPanel,
            ApplicationRequirementsPanel, CurrentDocumentShortfallPanel, DemoDataPanel, FinalAwardSummaryPanel;
        protected Panel ScopeOfWorkAttachmentPanel, TechnicalRequirementsAttachmentPanel,
            FinancialRequirementsAttachmentPanel;
        protected Literal ScopeOfWorkAttachmentStatus, TechnicalRequirementsAttachmentStatus,
            FinancialRequirementsAttachmentStatus;
        protected Literal FinalStatusSummary, FinancialApprovalSummary, WorkOrderSummary, AgreementSummary;
        protected Panel BudgetOpinionPanel, BudgetOpinionHistoryPanel, DocumentFormPanel, DocumentFilePanel,
            DocumentVersionHistoryPanel;
        protected Panel RevisionHistoryPanel, GisLocationPanel, GisBoundaryPanel, GisBoundaryLinePanel;
        protected Panel TenderWorkspaceLayout, TenderWorkspaceNav, TakeBackTenderPanel, PendingTaskPanel;
        protected TextBox ItemName, ItemDescription, Quantity, Unit, Rate, Remarks,
            DocumentNameText, DocumentDescriptionText, DocumentRemarksText, TakeBackReasonText;
        protected TextBox ApprovedBudgetAmount;
        protected FileUpload DocumentFile;
        protected Button AddBoqButton, UploadButton, SubmitWorkflowButton, ApproveButton, RejectButton;
        protected Button DeleteTenderButton, TakeBackTenderButton, ForwardTenderToCellButton;
        protected HiddenField EditingDocumentId, ReplacingDocumentFile;
        protected Literal DocumentFormTitle;
        protected LinkButton ShowDocumentFormButton, CancelDocumentFormButton;
        protected HyperLink BidsLink, WorkLink, EditTenderLink, ApplyTenderLink, FinalWorkflowLink,
            BackToTendersLink, GisImageLink, PendingTaskLink, WorkflowOverviewLink;
        protected HyperLink ScopeOfWorkAttachmentViewLink, ScopeOfWorkAttachmentDownloadLink,
            TechnicalRequirementsAttachmentViewLink, TechnicalRequirementsAttachmentDownloadLink,
            FinancialRequirementsAttachmentViewLink, FinancialRequirementsAttachmentDownloadLink;
        protected Image GisImagePreview;
        private int TenderId { get { return QueryId("id"); } }
        private string TenderStatus { get; set; }
        private DateTime TenderCreatedAt { get; set; }
        private int TenderDepartmentId { get; set; }
        private bool IsFinalWorkflow { get; set; }
        private bool IsDraft { get; set; }
        private bool IsEditableDraft { get; set; }
        private bool IsDocumentCorrectionStage { get; set; }
        private bool IsTenderCellUploadStage { get; set; }
        private bool IsAuthorizedTender { get; set; }
        private bool IsPublicationWindowOpen { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (TenderId <= 0)
            {
                Response.Redirect("~/Pages/Tenders.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            LoadTender();
            if (IsAuthorizedTender &&
                String.Equals(Request.QueryString["recalled"], "1", StringComparison.Ordinal))
            {
                Message.Text = "<div class=\"message success\">Tender recalled to the JE starting stage. Earlier approvals and workflow history were retained.</div>";
            }
            else if (IsAuthorizedTender &&
                String.Equals(Request.QueryString["workflowForwarded"], "1", StringComparison.Ordinal))
            {
                Message.Text = "<div class=\"message success\">Documents verified and the tender was forwarded to the next team in the configured approval workflow.</div>";
            }
            else if (IsAuthorizedTender &&
                String.Equals(Request.QueryString["saved"], "1", StringComparison.Ordinal))
            {
                bool documentsSaved = String.Equals(Request.QueryString["documentsSaved"], "1",
                    StringComparison.Ordinal);
                Message.Text = documentsSaved
                    ? "<div class=\"message success\">Tender and requirement documents saved successfully.</div>"
                    : "<div class=\"message success\">Tender details saved successfully.</div>";
            }
        }

        private void LoadTender()
        {
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                {
                    using (SqlCommand command = new SqlCommand(
                        @"SELECT t.TenderId,t.TenderNumber,t.Title,t.Description,t.EligibilityCriteria,t.TenderType,t.TenderCategory,t.EstimatedAmount,t.CurrentStatus,
                                 t.TenderSubcategoryId,sub.SubcategoryName,t.FinancialYear,
                                 t.EMDAmount,t.TenderDocumentFee,t.ProcessingFee,
                                 t.PublicationScheduledUtc,t.TechnicalBidOpeningScheduledUtc,t.FinancialBidOpeningScheduledUtc,
                                 t.PreBidMeetingUtc,t.PreBidLocation,t.PreBidDetails,
                                 req.ScopeOfWork,req.TechnicalRequirements,req.FinancialRequirements,
                                 req.AdditionalConditions,req.TermsAndConditions,
                                 gis.LocationName AS GisLocationName,gis.Latitude AS GisLatitude,
                                 gis.Longitude AS GisLongitude,gis.SelectedAreaSquareMeters,
                                 gis.BoundaryCoordinatesJson,gis.ImagePath AS GisImagePath,
                                 gis.BoundaryStartLatitude,gis.BoundaryStartLongitude,
                                 gis.BoundaryEndLatitude,gis.BoundaryEndLongitude,
                                 gis.BoundaryLineGeometryJson,
                                 gis.BoundaryGeometryType,gis.BoundaryGeometryJson,
                                 gis.ImageOriginalFileName AS GisImageOriginalFileName,
                                 t.WorkflowVersion,t.DepartmentId,
                                 CAST(CASE WHEN t.CurrentStatus=N'Draft' AND
                                     (t.WorkflowVersion=1 OR
                                      (t.WorkflowVersion=2 AND EXISTS
                                          (SELECT 1 FROM dbo.TenderWorkflowAssignments a
                                           INNER JOIN dbo.WorkflowStages ws ON ws.StageId=a.StageId
                                           WHERE a.TenderId=t.TenderId AND a.IsCurrent=1
                                             AND ws.StageName=N'Final_JE_SubmitTender'
                                             AND a.AssignedRoleId=@RoleId
                                             AND (a.AssignedUserId IS NULL OR a.AssignedUserId=@CurrentUserId)
                                             AND (a.AssignedUserId=@CurrentUserId OR
                                                  (@DepartmentId IS NOT NULL AND a.DepartmentId=@DepartmentId)))))
                                     THEN 1 ELSE 0 END AS bit) AS IsEditableDraft,
                                 CAST(CASE WHEN t.WorkflowVersion=2
                                      AND t.CurrentStatus=N'Pending JE Document Correction'
                                      AND EXISTS
                                      (
                                          SELECT 1
                                          FROM dbo.TenderWorkflowAssignments correctionAssignment
                                          INNER JOIN dbo.WorkflowStages correctionStage
                                            ON correctionStage.StageId=correctionAssignment.StageId
                                          INNER JOIN dbo.TenderDocumentShortfalls documentShortfall
                                            ON documentShortfall.TenderDocumentShortfallId=correctionAssignment.ShortfallId
                                          WHERE correctionAssignment.TenderId=t.TenderId
                                            AND correctionAssignment.IsCurrent=1
                                            AND correctionAssignment.AssignedRoleId=@RoleId
                                            AND (correctionAssignment.AssignedUserId IS NULL
                                                 OR correctionAssignment.AssignedUserId=@CurrentUserId)
                                            AND correctionAssignment.DepartmentId=t.DepartmentId
                                            AND (correctionAssignment.AssignedUserId=@CurrentUserId OR
                                                 (@DepartmentId IS NOT NULL
                                                  AND correctionAssignment.DepartmentId=@DepartmentId))
                                            AND correctionStage.StageName=N'Final_JE_CorrectTenderDocuments'
                                            AND documentShortfall.ResolutionStatus=N'Open'
                                            AND documentShortfall.DeadlineAtUtc>=SYSUTCDATETIME()
                                      ) THEN 1 ELSE 0 END AS bit) AS IsDocumentCorrectionStage,
                                 CAST(CASE WHEN t.WorkflowVersion=2 AND EXISTS
                                      (
                                          SELECT 1
                                          FROM dbo.TenderWorkflowAssignments cellAssignment
                                          INNER JOIN dbo.WorkflowStages cellStage
                                            ON cellStage.StageId=cellAssignment.StageId
                                          WHERE cellAssignment.TenderId=t.TenderId
                                            AND cellAssignment.IsCurrent=1
                                            AND cellAssignment.AssignedRoleId=@RoleId
                                            AND (cellAssignment.AssignedUserId IS NULL
                                                 OR cellAssignment.AssignedUserId=@CurrentUserId)
                                            AND cellAssignment.DepartmentId=t.DepartmentId
                                            AND (@DepartmentId IS NULL OR cellAssignment.DepartmentId=@DepartmentId)
                                            AND cellStage.StageName=N'Final_Cell_InitialTenderDocumentVerification'
                                            AND t.CurrentStatus=cellStage.StatusOnPending
                                      ) THEN 1 ELSE 0 END AS bit) AS IsTenderCellUploadStage,
                                 COALESCE((SELECT MIN(ah.ApprovalDate) FROM dbo.ApprovalHistory ah
                                           WHERE ah.TenderId=t.TenderId AND ah.NewStatus=N'Tender Published'),
                                          s.PublicationStartUtc) AS PublicationDate,
                                 t.SubmissionStartDate,t.SubmissionDeadline,t.CreatedDate,d.DepartmentName,u.FullName
                                 ,s.PublicationStartUtc,s.OriginalClosingUtc,s.CurrentClosingUtc,
                                 (SELECT COUNT(*) FROM dbo.TenderExtensionRequests e
                                  WHERE e.TenderId=t.TenderId AND e.ReviewStatus=N'Approved') AS ApprovedExtensionCount,
                                 CASE WHEN t.CurrentStatus=N'Tender Published'
                                           AND s.PublicationStartUtc<=SYSUTCDATETIME()
                                           AND s.CurrentClosingUtc>SYSUTCDATETIME() THEN CAST(1 AS bit)
                                      ELSE CAST(0 AS bit) END AS IsBidWindowOpen
                          FROM dbo.Tender t INNER JOIN dbo.Departments d ON d.DepartmentId=t.DepartmentId
                          INNER JOIN dbo.Users u ON u.UserId=t.CreatedBy
                          LEFT JOIN dbo.TenderSubcategories sub ON sub.SubcategoryId=t.TenderSubcategoryId
                          LEFT JOIN dbo.TenderRequirements req ON req.TenderId=t.TenderId
                          LEFT JOIN dbo.TenderGisLocations gis ON gis.TenderId=t.TenderId
                          LEFT JOIN dbo.TenderPublicationSchedule s ON s.TenderId=t.TenderId
                          WHERE t.TenderId=@TenderId AND t.IsDeleted=0
                            AND
                            (
                                (@CurrentUserId=0 AND
                                 s.PublicationStartUtc<=SYSUTCDATETIME()
                                 AND t.CurrentStatus NOT LIKE N'%cancel%'
                                 AND
                                    (EXISTS(SELECT 1 FROM dbo.ApprovalHistory publicHistory
                                            WHERE publicHistory.TenderId=t.TenderId AND publicHistory.NewStatus=N'Tender Published')
                                     OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowHistory publicWorkflowHistory
                                               WHERE publicWorkflowHistory.TenderId=t.TenderId
                                                 AND publicWorkflowHistory.WorkflowVersion=2
                                                 AND publicWorkflowHistory.NewStatus=N'Tender Published')))
                                OR (@CurrentUserId>0 AND @IsContractor=1 AND
                                    (EXISTS(SELECT 1 FROM dbo.ApprovalHistory publicHistory
                                            WHERE publicHistory.TenderId=t.TenderId AND publicHistory.NewStatus=N'Tender Published')
                                     OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowHistory publicWorkflowHistory
                                               WHERE publicWorkflowHistory.TenderId=t.TenderId
                                                 AND publicWorkflowHistory.WorkflowVersion=2
                                                 AND publicWorkflowHistory.NewStatus=N'Tender Published')
                                     OR (t.WorkflowVersion=2 AND t.CurrentStatus IN (N'Tender Published',N'Completed'))
                                     OR EXISTS(SELECT 1 FROM dbo.TenderWorkflowAssignments ownAssignment
                                               WHERE ownAssignment.TenderId=t.TenderId AND ownAssignment.IsCurrent=1
                                                 AND ownAssignment.AssignedRoleId=@RoleId
                                                 AND ownAssignment.AssignedUserId=@CurrentUserId)))
                                OR (@CurrentUserId>0 AND @IsContractor=0 AND
                                    (@IsJeAdministrator=1
                                     OR (t.WorkflowVersion=2 AND EXISTS
                                         (SELECT 1
                                          FROM dbo.TenderWorkflowAssignments assigned
                                          WHERE assigned.TenderId=t.TenderId AND assigned.IsCurrent=1
                                            AND assigned.AssignedRoleId=@RoleId
                                            AND (assigned.AssignedUserId IS NULL OR assigned.AssignedUserId=@CurrentUserId)
                                            AND assigned.DepartmentId=t.DepartmentId
                                            AND (assigned.AssignedUserId=@CurrentUserId OR @DepartmentId IS NULL
                                                 OR assigned.DepartmentId=@DepartmentId)))
                                     OR (t.WorkflowVersion=2 AND @CanMonitor=1
                                         AND @DepartmentId IS NOT NULL AND t.DepartmentId=@DepartmentId)
                                     OR (t.WorkflowVersion=2 AND EXISTS
                                         (SELECT 1
                                          FROM dbo.TenderWorkflowHistory priorAction
                                          WHERE priorAction.TenderId=t.TenderId
                                            AND priorAction.WorkflowVersion=2
                                            AND priorAction.RoleId=@RoleId
                                            AND priorAction.UserId=@CurrentUserId))
                                     OR (t.WorkflowVersion=1 AND
                                         (@CurrentRole<>N'DepartmentOfficer' OR t.CreatedBy=@CurrentUserId)
                                         AND (@DepartmentId IS NULL OR t.DepartmentId=@DepartmentId))))
                            );", connection))
                    {
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        ModuleDb.AddParameter(command, "@CurrentUserId", SqlDbType.Int, CurrentUserId);
                        ModuleDb.AddParameter(command, "@CurrentRole", SqlDbType.NVarChar, CurrentRole, 50);
                        ModuleDb.AddParameter(command, "@RoleId", SqlDbType.Int, CurrentRoleId);
                        ModuleDb.AddParameter(command, "@IsContractor", SqlDbType.Bit, HasAnyRole("Contractor"));
                        ModuleDb.AddParameter(command, "@IsJeAdministrator", SqlDbType.Bit, IsJeAdministrator);
                        ModuleDb.AddParameter(command, "@CanMonitor", SqlDbType.Bit,
                            !IsJeAdministrator && HasPermission("tenders.monitor"));
                        ModuleDb.AddParameter(command, "@DepartmentId", SqlDbType.Int,
                            CurrentDepartmentId.HasValue ? (object)CurrentDepartmentId.Value : null);
                        using (SqlDataReader reader = command.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                reader.Close();
                                DenyTenderAccess(connection);
                                return;
                            }
                            IsAuthorizedTender = true;
                            string tenderNumber = Convert.ToString(reader["TenderNumber"]);
                            TenderNumber.Text = PageTitle.Text = ModuleDb.Html(tenderNumber);
                            DemoDataPanel.Visible = tenderNumber.StartsWith("DEMO-SMC-",
                                StringComparison.OrdinalIgnoreCase);
                            TenderTitle.Text = ModuleDb.Html(reader["Title"]);
                            DepartmentName.Text = ModuleDb.Html(reader["DepartmentName"]);
                            Description.Text = ModuleDb.Html(reader["Description"]);
                            EligibilityCriteria.Text = ModuleDb.Html(reader["EligibilityCriteria"]);
                            EligibilityCriteriaPanel.Visible = reader["EligibilityCriteria"] != DBNull.Value &&
                                !String.IsNullOrWhiteSpace(Convert.ToString(reader["EligibilityCriteria"]));
                            TenderType.Text = ModuleDb.Html(reader["TenderType"]);
                            TenderCategory.Text = ModuleDb.Html(reader["TenderCategory"]);
                            TenderSubcategory.Text = ModuleDb.Html(reader["SubcategoryName"]);
                            FinancialYear.Text = ModuleDb.Html(reader["FinancialYear"]);
                            EstimatedAmount.Text = Convert.ToDecimal(reader["EstimatedAmount"]).ToString("N2", CultureInfo.CurrentCulture);
                            EMDAmount.Text = FormatMoney(reader["EMDAmount"]);
                            TenderDocumentFee.Text = FormatMoney(reader["TenderDocumentFee"]);
                            ProcessingFee.Text = FormatMoney(reader["ProcessingFee"]);
                            PublicationScheduledDate.Text = FormatIndiaDate(reader["PublicationScheduledUtc"]);
                            TechnicalBidOpeningDate.Text = FormatIndiaDate(reader["TechnicalBidOpeningScheduledUtc"]);
                            FinancialBidOpeningDate.Text = FormatIndiaDate(reader["FinancialBidOpeningScheduledUtc"]);
                            PreBidMeetingDate.Text = FormatIndiaDate(reader["PreBidMeetingUtc"]);
                            PreBidLocation.Text = ModuleDb.Html(reader["PreBidLocation"]);
                            PreBidDetails.Text = ModuleDb.Html(reader["PreBidDetails"]);
                            ScopeOfWork.Text = ModuleDb.Html(reader["ScopeOfWork"]);
                            TechnicalRequirements.Text = ModuleDb.Html(reader["TechnicalRequirements"]);
                            FinancialRequirements.Text = ModuleDb.Html(reader["FinancialRequirements"]);
                            AdditionalConditions.Text = ModuleDb.Html(reader["AdditionalConditions"]);
                            TermsAndConditions.Text = ModuleDb.Html(reader["TermsAndConditions"]);
                            ScopeOfWorkPreview.Text = RequirementPreview(reader["ScopeOfWork"]);
                            TechnicalRequirementsPreview.Text = RequirementPreview(reader["TechnicalRequirements"]);
                            FinancialRequirementsPreview.Text = RequirementPreview(reader["FinancialRequirements"]);
                            AdditionalConditionsPreview.Text = RequirementPreview(reader["AdditionalConditions"]);
                            TermsAndConditionsPreview.Text = RequirementPreview(reader["TermsAndConditions"]);
                            GisLocationName.Text = ModuleDb.Html(reader["GisLocationName"]);
                            GisLatitude.Text = FormatCoordinate(reader["GisLatitude"]);
                            GisLongitude.Text = FormatCoordinate(reader["GisLongitude"]);
                            GisSelectedArea.Text = FormatArea(reader["SelectedAreaSquareMeters"]);
                            string boundaryCoordinates = reader["BoundaryCoordinatesJson"] == DBNull.Value
                                ? String.Empty : Convert.ToString(reader["BoundaryCoordinatesJson"]);
                            GisBoundaryCoordinatesText.Text = ModuleDb.Html(boundaryCoordinates);
                            GisBoundaryPanel.Visible = !String.IsNullOrWhiteSpace(boundaryCoordinates);
                            bool hasLinearBoundary = reader["BoundaryLineGeometryJson"] != DBNull.Value;
                            string geometryJson = reader["BoundaryGeometryJson"] == DBNull.Value
                                ? String.Empty : Convert.ToString(reader["BoundaryGeometryJson"]);
                            if (String.IsNullOrWhiteSpace(geometryJson) && hasLinearBoundary)
                                geometryJson = Convert.ToString(reader["BoundaryLineGeometryJson"]);
                            GisMapGeometryJson.Value = geometryJson;
                            GisBoundaryStartText.Text = FormatCoordinate(reader["BoundaryStartLatitude"]) + ", " +
                                FormatCoordinate(reader["BoundaryStartLongitude"]);
                            GisBoundaryEndText.Text = FormatCoordinate(reader["BoundaryEndLatitude"]) + ", " +
                                FormatCoordinate(reader["BoundaryEndLongitude"]);
                            GisBoundaryLineGeometryText.Text = reader["BoundaryLineGeometryJson"] == DBNull.Value
                                ? String.Empty : ModuleDb.Html(Convert.ToString(reader["BoundaryLineGeometryJson"]));
                            GisBoundaryLinePanel.Visible = hasLinearBoundary;
                            GisLocationPanel.Visible = reader["GisLocationName"] != DBNull.Value ||
                                reader["GisLatitude"] != DBNull.Value || reader["GisLongitude"] != DBNull.Value ||
                                reader["SelectedAreaSquareMeters"] != DBNull.Value || reader["GisImagePath"] != DBNull.Value ||
                                hasLinearBoundary || !String.IsNullOrWhiteSpace(geometryJson) ||
                                !String.IsNullOrWhiteSpace(boundaryCoordinates) || IsJeAdministrator;
                            if (reader["GisImagePath"] != DBNull.Value)
                            {
                                string gisImageUrl = ResolveUrl("~/Pages/DocumentDownload.aspx?gisId=" +
                                    TenderId.ToString(CultureInfo.InvariantCulture) + "&preview=true");
                                GisImageLink.NavigateUrl = gisImageUrl;
                                string gisImageName = reader["GisImageOriginalFileName"] == DBNull.Value
                                    ? String.Empty
                                    : Path.GetFileName(Convert.ToString(reader["GisImageOriginalFileName"]));
                                GisImageLink.Text = String.IsNullOrWhiteSpace(gisImageName)
                                    ? "View GIS location image" : "View " + ModuleDb.Html(gisImageName);
                                GisImageLink.Visible = true;
                                GisImagePreview.ImageUrl = gisImageUrl;
                                GisImagePreview.Visible = true;
                            }
                            TenderStatus = Convert.ToString(reader["CurrentStatus"]);
                            IsFinalWorkflow = Convert.ToInt16(reader["WorkflowVersion"]) == 2;
                            IsEditableDraft = Convert.ToBoolean(reader["IsEditableDraft"]);
                            IsDocumentCorrectionStage = Convert.ToBoolean(reader["IsDocumentCorrectionStage"]);
                            IsTenderCellUploadStage = Convert.ToBoolean(reader["IsTenderCellUploadStage"]);
                            TenderDepartmentId = Convert.ToInt32(reader["DepartmentId"]);
                            CurrentStatus.Text = ModuleDb.Html(TenderStatus);
                            PublicationDate.Text = reader["PublicationDate"] == DBNull.Value ? "—" : FormatIndiaDate(reader["PublicationDate"]);
                            SubmissionStartDate.Text = FormatIndiaDate(reader["SubmissionStartDate"]);
                            SubmissionDeadline.Text = FormatIndiaDate(reader["SubmissionDeadline"]);
                            PublicationPeriod.Text = reader["PublicationStartUtc"] == DBNull.Value
                                ? "Not configured"
                                : HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(reader["PublicationStartUtc"])) +
                                  " to " + HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(reader["CurrentClosingUtc"])) + " IST";
                            ExtensionCount.Text = Convert.ToString(reader["ApprovedExtensionCount"], CultureInfo.InvariantCulture) + " of 3";
                            IsPublicationWindowOpen = Convert.ToBoolean(reader["IsBidWindowOpen"], CultureInfo.InvariantCulture);
                            CreatedBy.Text = ModuleDb.Html(reader["FullName"]);
                            TenderCreatedAt = Convert.ToDateTime(reader["CreatedDate"], CultureInfo.InvariantCulture);
                            CreatedDate.Text = TenderCreatedAt.ToString("dd MMM yyyy", CultureInfo.CurrentCulture);
                        }

                    }
                    BindChildTables(connection);
                    BindWorkflowTimeline(connection);
                    BindDocumentShortfallSummary(connection);
                    BindWorkspaceStatus(connection);
                    TakeBackTenderPanel.Visible = BindTakeBackSummary(connection);
                }
                IsDraft = String.Equals(TenderStatus, "Draft", StringComparison.OrdinalIgnoreCase);
                bool isBudgetRevision = String.Equals(TenderStatus, "Budget Revision Required", StringComparison.OrdinalIgnoreCase);
                BackToTendersLink.NavigateUrl = CurrentUserId == 0 || HasAnyRole("Contractor")
                    ? "~/Pages/Home.aspx#published-tenders"
                    : "~/Pages/Tenders.aspx";
                AuthenticatedWorkflowPanel.Visible = CurrentUserId > 0;
                RevisionHistoryPanel.Visible = CurrentUserId > 0 && !HasAnyRole("Contractor");
                bool canOpenFinalWorkflow = IsFinalWorkflow && CurrentUserId > 0 &&
                    (HasPermission("tenders.monitor") || HasPermission("tender.create.department") ||
                     HasPermission("tender.cell.verify") || HasPermission("shortfall.respond.own") ||
                     HasPermission("shortfall.approve") || HasPermission("shortfall.clear") ||
                     HasPermission("financial.open.approve") || HasPermission("financial.open.execute") ||
                     HasPermission("financial.approve.final") || HasPermission("workorder.manage") ||
                     HasPermission("agreement.manage") || HasPermission("system.admin"));
                bool canResumeJeSubmission = IsFinalWorkflow && IsEditableDraft &&
                    HasPermission("tender.create.department");
                ForwardTenderToCellButton.Visible = canResumeJeSubmission;
                FinalWorkflowLink.Visible = canOpenFinalWorkflow;
                FinalWorkflowLink.Text = canResumeJeSubmission
                    ? "Open JE document review"
                    : "Open finalized workflow";
                FinalWorkflowLink.CssClass = "button secondary";
                FinalWorkflowLink.ToolTip = canResumeJeSubmission
                    ? "Open the JE workflow checklist and record document verification decisions."
                    : "Open the tender's workflow stages and history.";
                FinalWorkflowLink.NavigateUrl = "~/Pages/TenderWorkflow.aspx?id=" + TenderId.ToString(CultureInfo.InvariantCulture);
                bool budgetApprovalPending = String.Equals(TenderStatus, "Budget Approval Pending", StringComparison.OrdinalIgnoreCase);
                BudgetOpinionHistoryPanel.Visible = CurrentUserId > 0 && !HasAnyRole("Contractor") &&
                    (!IsFinalWorkflow || BudgetOpinionsGrid.Rows.Count > 0) &&
                    (budgetApprovalPending || BudgetOpinionsGrid.Rows.Count > 0);
                BudgetOpinionStatus.Text = budgetApprovalPending
                    ? "Pending"
                    : BudgetOpinionsGrid.Rows.Count > 0 ? "Historical opinions recorded" : "Not required at this stage";
                BudgetOpinionPanel.Visible = budgetApprovalPending && IsJeAdministrator;
                if (budgetApprovalPending)
                {
                    ApproveButton.Text = "Positive budget opinion";
                    RejectButton.Text = "Negative budget opinion — return for revision";
                }
                bool isAdministrator = IsJeAdministrator;
                EditTenderLink.Visible = (IsEditableDraft && isAdministrator) ||
                    (isBudgetRevision && !IsFinalWorkflow &&
                     (isAdministrator || HasAnyRole("DepartmentOfficer")));
                EditTenderLink.Text = isBudgetRevision ? "Revise proposal" : "Edit draft";
                EditTenderLink.NavigateUrl = "~/Pages/TenderForm.aspx?id=" + TenderId.ToString(CultureInfo.InvariantCulture);
                DeleteTenderButton.Visible = IsEditableDraft && isAdministrator;
                AddBoqPanel.Visible = CanManageTenderPreparation();
                UploadPanel.Visible = IsFinalWorkflow
                    ? CanUploadTenderDocuments()
                    : false;
                bool acceptingBids = String.Equals(
                    TenderStatus, "Tender Published", StringComparison.OrdinalIgnoreCase) &&
                    IsPublicationWindowOpen;
                ApplyTenderLink.Visible = acceptingBids &&
                    (CurrentUserId == 0 || HasAnyRole("Contractor"));
                ApplicationMessage.Text = String.Empty;
                if (!acceptingBids)
                {
                    ApplicationMessage.Text = "<p class=\"muted\">Bid submission is available only during the approved publication period.</p>";
                }
                else if (CurrentUserId > 0 && !HasAnyRole("Contractor"))
                {
                    ApplicationMessage.Text = "<div class=\"message\">A contractor account is required to submit a bid.</div>";
                }
                if (ApplyTenderLink.Visible)
                {
                    ApplyTenderLink.NavigateUrl = CurrentUserId == 0
                        ? "~/Pages/Login.aspx?applyTenderId=" + TenderId.ToString(CultureInfo.InvariantCulture)
                        : "~/Pages/Bids.aspx?tenderId=" + TenderId.ToString(CultureInfo.InvariantCulture);
                    ApplyTenderLink.Text = CurrentUserId == 0 ? "Sign in to apply" : "Apply for this tender";
                }
                BoqGrid.Columns[6].Visible = AddBoqPanel.Visible;
                WorkflowTransition transition = IsFinalWorkflow ? null : WorkflowRules.ForStatus(TenderStatus);
                SubmitWorkflowButton.Visible = transition != null && transition.SubmitRoles.Length > 0 &&
                    WorkflowRolesAllowed(transition.SubmitRoles);
                if (String.Equals(TenderStatus, "Tender Published", StringComparison.OrdinalIgnoreCase))
                    SubmitWorkflowButton.Visible = false;
                ApproveButton.Visible = transition != null && transition.ApproverRoles.Length > 0 &&
                    WorkflowRolesAllowed(transition.ApproverRoles);
                RejectButton.Visible = ApproveButton.Visible;
                BidsLink.NavigateUrl = "~/Pages/Bids.aspx?tenderId=" + TenderId.ToString(CultureInfo.InvariantCulture);
                BidsLink.Visible = IsBidStageOrLater(TenderStatus);
                WorkLink.NavigateUrl = "~/Pages/WorkManagement.aspx?tenderId=" + TenderId.ToString(CultureInfo.InvariantCulture);
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "Tender detail could not be loaded.", ex);
                Message.Text = "<div class=\"message\">Tender details could not be loaded. Please retry or contact support.</div>";
            }
        }

        private void BindChildTables(SqlConnection connection)
        {
            BindRequirementDocumentAttachments(connection);
            BindGrid(connection, BoqGrid,
                @"SELECT BOQId,ItemName,Description,Quantity,Unit,Rate,Amount FROM dbo.BOQ WHERE TenderId=@TenderId ORDER BY BOQId;");
            BindTenderDocuments(connection);
            BindDocumentFileHistory(connection);
            BindFinalAwardRecords(connection);
            string historyQuery = IsFinalWorkflow
                ? @"SELECT history.ApprovalStage,history.PreviousStageName,history.NewStageName,
                           history.PreviousStatus,history.NewStatus,history.Status,history.ActionTakenBy,
                           history.RoleAtAction,history.Remarks,history.ApprovalDate,history.ActionSource
                    FROM
                    (
                        SELECT COALESCE(h.PreviousStageName,s.StageName) AS PreviousStageName,
                               COALESCE(h.NewStageName,s.StageName) AS NewStageName,
                               s.StageName AS ApprovalStage,h.PreviousStatus,h.NewStatus,
                               h.ActionName AS Status,actor.FullName AS ActionTakenBy,
                               COALESCE(h.ActorRoleCode,role.RoleCode,role.RoleName) AS RoleAtAction,
                               h.Remarks,h.ActionAtUtc AS ApprovalDate,
                               CASE WHEN h.ActionName IN (N'ExpireShortfall',N'ExpireTenderShortfall')
                                    THEN N'Automatic' ELSE N'Workflow' END AS ActionSource
                        FROM dbo.TenderWorkflowHistory h
                        LEFT JOIN dbo.WorkflowStages s ON s.StageId=h.StageId
                        INNER JOIN dbo.Users actor ON actor.UserId=h.UserId
                        LEFT JOIN dbo.Roles role ON role.RoleId=h.RoleId
                        WHERE h.TenderId=@TenderId AND h.WorkflowVersion=2
                        UNION ALL
                        SELECT NULL,NULL,NULL,NULL,NULL,a.Action,actor.FullName,
                               COALESCE(a.RoleAtAction,role.RoleCode,role.RoleName),a.Details,
                               a.CreatedDate,
                               CASE WHEN a.Action LIKE N'Auto%' OR a.Action=N'ExpireTenderShortfall'
                                    THEN N'Automatic' ELSE N'Manual' END
                        FROM dbo.AuditLog a
                        LEFT JOIN dbo.Users actor ON actor.UserId=a.UserId
                        LEFT JOIN dbo.Roles role ON role.RoleId=actor.RoleId
                        WHERE a.Action NOT IN (N'WorkflowTransition',N'TakeBackTender')
                          AND NOT (a.EntityName=N'Tender' AND a.EntityId=@TenderId AND a.Action=N'Create')
                          AND
                          (
                              (a.EntityName=N'Tender' AND a.EntityId=@TenderId)
                              OR (a.EntityName=N'TenderDocument' AND EXISTS
                                  (SELECT 1 FROM dbo.TenderDocuments d
                                   WHERE d.DocumentId=a.EntityId AND d.TenderId=@TenderId))
                              OR (a.EntityName=N'BOQItem' AND EXISTS
                                  (SELECT 1 FROM dbo.BOQ b
                                   WHERE b.BOQId=a.EntityId AND b.TenderId=@TenderId))
                              OR (a.EntityName=N'TenderGisLocation' AND a.EntityId=@TenderId)
                          )
                    ) history
                    ORDER BY history.ApprovalDate,history.Status;"
                : @"SELECT history.ApprovalStage,history.PreviousStageName,history.NewStageName,
                           history.PreviousStatus,history.NewStatus,history.Status,history.ActionTakenBy,
                           history.RoleAtAction,history.Remarks,history.ApprovalDate,history.ActionSource
                    FROM
                    (
                        SELECT NULL AS PreviousStageName,h.ApprovalStage AS NewStageName,
                               h.ApprovalStage,h.PreviousStatus,h.NewStatus,h.Status,actor.FullName AS ActionTakenBy,
                               h.RoleAtAction,h.Remarks,h.ApprovalDate,N'Workflow' AS ActionSource
                        FROM dbo.ApprovalHistory h
                        INNER JOIN dbo.Users actor ON actor.UserId=h.ApprovedBy
                        WHERE h.TenderId=@TenderId
                        UNION ALL
                        SELECT NULL,NULL,NULL,NULL,NULL,a.Action,actor.FullName,
                               COALESCE(a.RoleAtAction,role.RoleCode,role.RoleName),a.Details,a.CreatedDate,
                               CASE WHEN a.Action LIKE N'Auto%' OR a.Action=N'ExpireTenderShortfall'
                                    THEN N'Automatic' ELSE N'Manual' END
                        FROM dbo.AuditLog a
                        LEFT JOIN dbo.Users actor ON actor.UserId=a.UserId
                        LEFT JOIN dbo.Roles role ON role.RoleId=actor.RoleId
                        WHERE a.Action NOT IN
                            (N'Submitted',N'Approved',N'Rejected',N'WorkflowTransition',N'TakeBackTender')
                          AND
                          (
                              (a.EntityName=N'Tender' AND a.EntityId=@TenderId)
                              OR (a.EntityName=N'TenderDocument' AND EXISTS
                                  (SELECT 1 FROM dbo.TenderDocuments d
                                   WHERE d.DocumentId=a.EntityId AND d.TenderId=@TenderId))
                              OR (a.EntityName=N'BOQItem' AND EXISTS
                                  (SELECT 1 FROM dbo.BOQ b
                                   WHERE b.BOQId=a.EntityId AND b.TenderId=@TenderId))
                              OR (a.EntityName=N'TenderGisLocation' AND a.EntityId=@TenderId)
                          )
                    ) history
                    ORDER BY history.ApprovalDate,history.Status;";
            BindGrid(connection, HistoryGrid, historyQuery);
            BindGrid(connection, RevisionHistoryGrid,
                @"SELECT r.RevisionNumber,r.ActionName,r.RevisionReason,r.RevisedAtUtc,u.FullName AS RevisedBy
                  FROM dbo.TenderRevisions r INNER JOIN dbo.Users u ON u.UserId=r.RevisedBy
                  WHERE r.TenderId=@TenderId ORDER BY r.RevisionNumber DESC;");
            BindGrid(connection, BudgetOpinionsGrid,
                @"SELECT o.Opinion,o.ApprovedAmount,o.OpinionAtUtc,o.Remarks,u.FullName AS ActionTakenBy
                  FROM dbo.TenderBudgetOpinions o INNER JOIN dbo.Users u ON u.UserId=o.ApprovedBy
                  WHERE o.TenderId=@TenderId ORDER BY o.OpinionAtUtc DESC;");
            ApplicationRequirementsPanel.Visible = IsFinalWorkflow &&
                String.Equals(TenderStatus, "Tender Published", StringComparison.OrdinalIgnoreCase);
            if (ApplicationRequirementsPanel.Visible)
            {
                BindGrid(connection, ApplicationRequirementsGrid,
                    @"SELECT DocumentType,Description,IsMandatory,AllowedExtensions,MaxFileSizeBytes
                      FROM dbo.TenderRequiredBidDocuments WHERE TenderId=@TenderId ORDER BY DocumentType;");
            }
        }

        private void BindWorkspaceStatus(SqlConnection connection)
        {
            WorkspaceTenderNumber.Text = TenderNumber.Text;
            WorkspaceTenderTitle.Text = TenderTitle.Text;
            WorkspaceDepartment.Text = DepartmentName.Text;
            WorkspaceStage.Text = TrackerCurrentStage.Text;
            WorkspaceStatus.Text = CurrentStatus.Text;
            TenderWorkspaceNav.Visible = CurrentUserId > 0 && !HasAnyRole("Contractor");
            TenderWorkspaceLayout.CssClass = TenderWorkspaceNav.Visible
                ? "tender-workspace-layout has-tender-nav"
                : "tender-workspace-layout";
            WorkflowOverviewLink.Text = "Workflow, approvals & history";
            WorkflowOverviewLink.NavigateUrl = "~/Pages/TenderWorkflow.aspx?id=" +
                TenderId.ToString(CultureInfo.InvariantCulture);

            using (SqlCommand command = new SqlCommand(
                @"SELECT COUNT(d.DocumentId) AS DocumentCount,
                         COALESCE(SUM(CASE WHEN COALESCE(latest.VerificationStatus,
                             CASE WHEN d.VerifiedAtUtc IS NOT NULL THEN d.VerificationStatus END)=N'Verified'
                             THEN 1 ELSE 0 END),0) AS VerifiedCount,
                         COALESCE(MAX(CASE WHEN COALESCE(dt.TypeName,d.DocumentType)=N'Scope of Work'
                             THEN 1 ELSE 0 END),0) AS HasScopeOfWork,
                         COALESCE(MAX(CASE WHEN COALESCE(dt.TypeName,d.DocumentType)=N'Technical Requirements'
                             THEN 1 ELSE 0 END),0) AS HasTechnicalRequirements,
                         COALESCE(MAX(CASE WHEN COALESCE(dt.TypeName,d.DocumentType)=N'Financial Requirements'
                             THEN 1 ELSE 0 END),0) AS HasFinancialRequirements
                  FROM dbo.TenderDocuments d
                  LEFT JOIN dbo.DocumentTypes dt ON dt.DocumentTypeId=d.DocumentTypeId
                  OUTER APPLY
                  (
                      SELECT TOP (1) h.VerificationStatus
                      FROM dbo.TenderRequirementVerificationHistory h
                      WHERE h.TenderId=d.TenderId AND h.DocumentId=d.DocumentId
                        AND h.ReviewStage=N'JE' AND h.DocumentRevision=d.DocumentRevision
                      ORDER BY h.ReviewedAtUtc DESC,h.VerificationHistoryId DESC
                  ) latest
                  WHERE d.TenderId=@TenderId AND d.IsDeleted=0;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read())
                        throw new InvalidOperationException("Tender document status could not be calculated.");
                    int documentCount = Convert.ToInt32(reader["DocumentCount"], CultureInfo.InvariantCulture);
                    int verifiedCount = Convert.ToInt32(reader["VerifiedCount"], CultureInfo.InvariantCulture);
                    int presentRequired = Convert.ToInt32(reader["HasScopeOfWork"], CultureInfo.InvariantCulture) +
                        Convert.ToInt32(reader["HasTechnicalRequirements"], CultureInfo.InvariantCulture) +
                        Convert.ToInt32(reader["HasFinancialRequirements"], CultureInfo.InvariantCulture);
                    int missingRequired = 3 - presentRequired;
                    string status = documentCount == 0 || missingRequired > 0
                        ? "Pending · " + missingRequired.ToString(CultureInfo.InvariantCulture) + " required"
                        : verifiedCount == documentCount ? "Verified"
                        : "Uploaded · " + verifiedCount.ToString(CultureInfo.InvariantCulture) + "/" +
                          documentCount.ToString(CultureInfo.InvariantCulture) + " verified";
                    DocumentWorkspaceStatus.Text = HttpUtility.HtmlEncode(status);
                }
            }

            int boqCount;
            using (SqlCommand command = new SqlCommand(
                "SELECT COUNT(1) FROM dbo.BOQ WHERE TenderId=@TenderId;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                boqCount = Convert.ToInt32(command.ExecuteScalar(), CultureInfo.InvariantCulture);
            }
            BoqWorkspaceStatus.Text = boqCount == 0
                ? "Pending"
                : "Recorded · " + boqCount.ToString(CultureInfo.InvariantCulture) + " items";
            BoqSectionStatus.Text = HttpUtility.HtmlEncode(BoqWorkspaceStatus.Text);

            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) COALESCE(BoundaryGeometryType,
                             CASE WHEN BoundaryLineGeometryJson IS NOT NULL THEN N'LineString' END) AS BoundaryGeometryType,
                         CASE WHEN (BoundaryGeometryJson IS NOT NULL AND ISJSON(BoundaryGeometryJson)=1)
                                   OR (BoundaryLineGeometryJson IS NOT NULL AND ISJSON(BoundaryLineGeometryJson)=1)
                              THEN 1 ELSE 0 END AS HasValidGeometry
                  FROM dbo.TenderGisLocations WHERE TenderId=@TenderId;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read() || Convert.ToInt32(reader["HasValidGeometry"], CultureInfo.InvariantCulture) != 1)
                    {
                        GisWorkspaceStatus.Text = "Pending";
                    }
                    else
                    {
                        string type = reader["BoundaryGeometryType"] == DBNull.Value
                            ? String.Empty : Convert.ToString(reader["BoundaryGeometryType"]);
                        string gisStatus = String.Equals(type, "Polygon", StringComparison.OrdinalIgnoreCase)
                            ? "Completed · polygon"
                            : String.Equals(type, "LineString", StringComparison.OrdinalIgnoreCase)
                                ? "Completed · 2 points" : "Completed";
                        GisWorkspaceStatus.Text = HttpUtility.HtmlEncode(gisStatus);
                    }
                }
            }

            BindPendingWorkflowTask(connection);
        }

        private void BindPendingWorkflowTask(SqlConnection connection)
        {
            PendingTaskPanel.Visible = false;
            if (!TenderWorkspaceNav.Visible || !IsAuthorizedTender)
                return;

            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) stage.StageName,assignment.AssignedRoleId,
                         assignment.AssignedUserId,assignment.DepartmentId
                  FROM dbo.Tender t
                  INNER JOIN dbo.TenderWorkflowAssignments assignment
                    ON assignment.TenderId=t.TenderId AND assignment.IsCurrent=1
                  INNER JOIN dbo.WorkflowStages stage
                    ON stage.StageId=assignment.StageId AND stage.WorkflowVersion=2
                  WHERE t.TenderId=@TenderId AND t.WorkflowVersion=2
                  ORDER BY assignment.AssignedAtUtc DESC,assignment.AssignmentId DESC;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read())
                        return;

                    string stageName = Convert.ToString(reader["StageName"]);
                    int assignedRoleId = Convert.ToInt32(reader["AssignedRoleId"], CultureInfo.InvariantCulture);
                    object assignedUserId = reader["AssignedUserId"];
                    int assignedDepartmentId = reader["DepartmentId"] == DBNull.Value
                        ? 0
                        : Convert.ToInt32(reader["DepartmentId"], CultureInfo.InvariantCulture);
                    TenderPendingTaskInfo task = TenderPendingTaskCatalog.Find(stageName);
                    if (task == null || !HasPermission(task.PermissionKey) || assignedRoleId != CurrentRoleId ||
                        (assignedUserId != DBNull.Value &&
                         Convert.ToInt32(assignedUserId, CultureInfo.InvariantCulture) != CurrentUserId) ||
                        (task.PermissionKey == "tender.create.department" &&
                         (!CurrentDepartmentId.HasValue || assignedDepartmentId != CurrentDepartmentId.Value)))
                        return;

                    string label = task.Label;
                    string url = task.GetUrl(TenderId);
                    if (String.Equals(stageName, "Final_JE_SubmitTender", StringComparison.Ordinal))
                    {
                        if (!DocumentWorkspaceStatus.Text.StartsWith("Verified", StringComparison.OrdinalIgnoreCase))
                        {
                            label = "Documents";
                            url = "~/Pages/TenderDetails.aspx?id=" + TenderId.ToString(CultureInfo.InvariantCulture) +
                                "#tender-documents-section";
                        }
                        else if (BoqWorkspaceStatus.Text.StartsWith("Pending", StringComparison.OrdinalIgnoreCase))
                        {
                            label = "BOQ";
                            url = "~/Pages/TenderDetails.aspx?id=" + TenderId.ToString(CultureInfo.InvariantCulture) +
                                "#tender-boq-section";
                        }
                        else if (GisWorkspaceStatus.Text.StartsWith("Pending", StringComparison.OrdinalIgnoreCase))
                        {
                            label = "GIS Map";
                            url = "~/Pages/TenderForm.aspx?id=" + TenderId.ToString(CultureInfo.InvariantCulture) +
                                "&step=3";
                        }
                    }

                    PendingTaskLink.Text = label;
                    PendingTaskLink.NavigateUrl = ResolveUrl(url);
                    PendingTaskPanel.Visible = true;
                }
            }
        }

        private bool BindTakeBackSummary(SqlConnection connection)
        {
            if (!IsJeAdministrator || !IsFinalWorkflow) return false;
            using (SqlCommand command = new SqlCommand(
                @"SELECT s.StageName,s.StageOrder,s.StatusOnPending,t.CurrentStatus,
                         role.RoleName,assigned.FullName AS AssignedOfficer,d.DepartmentName,
                         initialStage.StageOrder AS InitialStageOrder,
                         publishStage.StageOrder AS PublishStageOrder
                  FROM dbo.Tender t
                  INNER JOIN dbo.TenderWorkflowAssignments a
                    ON a.TenderId=t.TenderId AND a.IsCurrent=1
                  INNER JOIN dbo.WorkflowStages s ON s.StageId=a.StageId
                  INNER JOIN dbo.Roles role ON role.RoleId=a.AssignedRoleId
                  LEFT JOIN dbo.Users assigned ON assigned.UserId=a.AssignedUserId
                  INNER JOIN dbo.Departments d ON d.DepartmentId=t.DepartmentId
                  INNER JOIN dbo.WorkflowStages initialStage
                    ON initialStage.WorkflowVersion=2 AND initialStage.IsActive=1
                    AND initialStage.StageName=N'Final_JE_SubmitTender'
                  INNER JOIN dbo.WorkflowStages publishStage
                    ON publishStage.WorkflowVersion=2 AND publishStage.IsActive=1
                    AND publishStage.StageName=N'Final_JE_PublishTender'
                  WHERE t.TenderId=@TenderId AND t.WorkflowVersion=2 AND t.IsDeleted=0;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read()) return false;
                    string stage = Convert.ToString(reader["StageName"]);
                    string status = Convert.ToString(reader["CurrentStatus"]);
                    int stageOrder = Convert.ToInt32(reader["StageOrder"], CultureInfo.InvariantCulture);
                    int initialOrder = Convert.ToInt32(reader["InitialStageOrder"], CultureInfo.InvariantCulture);
                    int publishOrder = Convert.ToInt32(reader["PublishStageOrder"], CultureInfo.InvariantCulture);
                    bool terminal = String.Equals(status, "Tender Published", StringComparison.OrdinalIgnoreCase) ||
                        String.Equals(status, "Completed", StringComparison.OrdinalIgnoreCase) ||
                        status.IndexOf("cancel", StringComparison.OrdinalIgnoreCase) >= 0;
                    if (stageOrder <= initialOrder || stageOrder >= publishOrder || terminal ||
                        !String.Equals(status, Convert.ToString(reader["StatusOnPending"]), StringComparison.Ordinal))
                        return false;

                    string assignedOfficer = reader["AssignedOfficer"] == DBNull.Value
                        ? "role queue" : Convert.ToString(reader["AssignedOfficer"]);
                    CurrentAssignmentSummary.Text =
                        "<p class=\"tender-assignment-summary\"><strong>Current stage:</strong> " +
                        HttpUtility.HtmlEncode(stage) + " &nbsp; <strong>Assigned team:</strong> " +
                        HttpUtility.HtmlEncode(Convert.ToString(reader["RoleName"])) + " — " +
                        HttpUtility.HtmlEncode(Convert.ToString(reader["DepartmentName"])) +
                        " &nbsp; <strong>Assigned officer:</strong> " +
                        HttpUtility.HtmlEncode(assignedOfficer) + "</p>";
                    return true;
                }
            }
        }

        private static string RequirementPreview(object value)
        {
            string text = value == null || value == DBNull.Value
                ? String.Empty : Convert.ToString(value).Trim();
            if (text.Length == 0) return "Not provided";
            text = text.Replace("\r", " ").Replace("\n", " ");
            if (text.Length > 145) text = text.Substring(0, 142).TrimEnd() + "...";
            return HttpUtility.HtmlEncode(text);
        }

        protected void TakeBackTenderButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess()) return;
            if (!IsJeAdministrator)
            {
                ShowError("Only JE can take a tender back from another workflow team.");
                return;
            }

            string reason = (TakeBackReasonText.Text ?? String.Empty).Trim();
            if (reason.Length == 0 || reason.Length > 2000)
            {
                ShowError("Enter a take-back reason of 1 to 2,000 characters.");
                return;
            }

            try
            {
                TenderFinalizedWorkflowService.RecallToJe(TenderId, CurrentUserId, CurrentRoleId,
                    CurrentRoleCode, reason, Request.UserHostAddress);
                Response.Redirect("~/Pages/TenderDetails.aspx?id=" +
                    TenderId.ToString(CultureInfo.InvariantCulture) + "&recalled=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "JE tender take-back failed.", ex);
                ShowError("The tender could not be taken back. Refresh the page and retry.");
            }
            catch (InvalidOperationException ex)
            {
                ShowError(ex.Message);
            }
        }

        private void BindWorkflowTimeline(SqlConnection connection)
        {
            if (IsFinalWorkflow)
            {
                BindFinalWorkflowTimeline(connection);
                return;
            }

            string currentStageName = null;
            string assignedOfficer = null;
            if (IsFinalWorkflow)
            {
                using (SqlCommand command = new SqlCommand(
                    @"SELECT s.StageName,assignedUser.FullName AS AssignedOfficer
                      FROM dbo.TenderWorkflowAssignments a
                      INNER JOIN dbo.WorkflowStages s ON s.StageId=a.StageId
                      LEFT JOIN dbo.Users assignedUser ON assignedUser.UserId=a.AssignedUserId
                      WHERE a.TenderId=@TenderId AND a.IsCurrent=1;", connection))
                {
                    ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            currentStageName = Convert.ToString(reader["StageName"]);
                            assignedOfficer = reader["AssignedOfficer"] == DBNull.Value
                                ? null : Convert.ToString(reader["AssignedOfficer"]);
                        }
                    }
                }
            }

            DataTable history = new DataTable();
            string historyQuery = IsFinalWorkflow
                ? @"SELECT s.StageName,h.ActionName,h.NewStatus,h.Remarks,h.ActionAtUtc,
                           actor.FullName AS ActionBy,h.ActorRoleCode
                    FROM dbo.TenderWorkflowHistory h
                    LEFT JOIN dbo.WorkflowStages s ON s.StageId=h.StageId
                    INNER JOIN dbo.Users actor ON actor.UserId=h.UserId
                    WHERE h.TenderId=@TenderId AND h.WorkflowVersion=2
                    ORDER BY h.ActionAtUtc,h.WorkflowHistoryId;"
                : @"SELECT h.ApprovalStage AS StageName,h.ApprovalStage AS ActionName,
                           h.NewStatus,h.Remarks,h.ApprovalDate AS ActionAtUtc,
                           actor.FullName AS ActionBy,h.RoleAtAction AS ActorRoleCode
                    FROM dbo.ApprovalHistory h
                    INNER JOIN dbo.Users actor ON actor.UserId=h.ApprovedBy
                    WHERE h.TenderId=@TenderId
                    ORDER BY h.ApprovalDate;";
            using (SqlCommand command = new SqlCommand(historyQuery, connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                adapter.Fill(history);
            }

            int currentGroup = IsFinalWorkflow
                ? TimelineGroupForStage(currentStageName)
                : TimelineGroupForStatus(TenderStatus);
            if (String.Equals(TenderStatus, "Completed", StringComparison.OrdinalIgnoreCase))
                currentGroup = 7;

            DataTable timeline = new DataTable();
            timeline.Columns.Add("StageNumber", typeof(int));
            timeline.Columns.Add("StageTitle", typeof(string));
            timeline.Columns.Add("ResponsibleRole", typeof(string));
            timeline.Columns.Add("AssignedOfficer", typeof(string));
            timeline.Columns.Add("Status", typeof(string));
            timeline.Columns.Add("StatusClass", typeof(string));
            timeline.Columns.Add("SubmissionDate", typeof(string));
            timeline.Columns.Add("ApprovalDate", typeof(string));
            timeline.Columns.Add("Remarks", typeof(string));
            timeline.Columns.Add("ActionHistory", typeof(string));
            timeline.Columns.Add("IsCurrent", typeof(bool));

            string[] titles =
            {
                "Initial document verification",
                "Tender Cell document verification",
                "Tender publication and technical-bid verification",
                "Financial bid approval",
                "Tender data entry",
                "Chief Audit approval",
                "Work Order and Tender Agreement"
            };
            string[] roles =
            {
                "Junior Engineer (JE)",
                "Nivida Kakas / Tender Cell",
                "JE / Tender Cell",
                "Nivida Samiti Adhyaksha",
                "Junior Engineer (JE)",
                "Chief Audit",
                "Junior Engineer (JE)"
            };

            for (int group = 1; group <= 7; group++)
            {
                List<DataRow> groupHistory = new List<DataRow>();
                foreach (DataRow entry in history.Rows)
                {
                    int entryGroup = TimelineGroupForStage(Convert.ToString(entry["StageName"]));
                    if (entryGroup == 0)
                        entryGroup = TimelineGroupForStatus(Convert.ToString(entry["NewStatus"]));
                    if (entryGroup == group) groupHistory.Add(entry);
                }

                DataRow latest = groupHistory.Count == 0 ? null : groupHistory[groupHistory.Count - 1];
                bool isCurrent = currentGroup == group && !String.Equals(
                    TenderStatus, "Completed", StringComparison.OrdinalIgnoreCase);
                string status;
                string statusClass;
                bool returned = latest != null &&
                    (Convert.ToString(latest["NewStatus"]).IndexOf("Reject", StringComparison.OrdinalIgnoreCase) >= 0 ||
                     Convert.ToString(latest["NewStatus"]).IndexOf("Return", StringComparison.OrdinalIgnoreCase) >= 0);
                bool shortfall = isCurrent &&
                    ((TenderStatus ?? String.Empty).IndexOf("Shortfall", StringComparison.OrdinalIgnoreCase) >= 0 ||
                     (currentStageName ?? String.Empty).IndexOf("Shortfall", StringComparison.OrdinalIgnoreCase) >= 0);

                if (shortfall)
                {
                    status = "Shortfall Raised";
                    statusClass = "shortfall";
                }
                else if (isCurrent)
                {
                    status = "Pending / Current Stage";
                    statusClass = "current";
                }
                else if (group < currentGroup || currentGroup == 7)
                {
                    status = "Completed";
                    statusClass = "completed";
                }
                else if (returned)
                {
                    status = "Rejected / Returned";
                    statusClass = "returned";
                }
                else
                {
                    status = "Upcoming";
                    statusClass = "upcoming";
                }

                string actionHistory = String.Empty;
                int firstHistory = Math.Max(0, groupHistory.Count - 6);
                for (int index = firstHistory; index < groupHistory.Count; index++)
                {
                    DataRow entry = groupHistory[index];
                    string actionDate = Convert.ToDateTime(entry["ActionAtUtc"], CultureInfo.InvariantCulture)
                        .ToString("dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture);
                    string line = actionDate + " — " + Convert.ToString(entry["ActionName"]) +
                        " (" + Convert.ToString(entry["NewStatus"]) + ")";
                    if (entry["Remarks"] != DBNull.Value &&
                        !String.IsNullOrWhiteSpace(Convert.ToString(entry["Remarks"])))
                        line += ": " + Convert.ToString(entry["Remarks"]);
                    actionHistory += (actionHistory.Length == 0 ? String.Empty : Environment.NewLine) + line;
                }

                string submissionDate = groupHistory.Count == 0
                    ? "—"
                    : Convert.ToDateTime(groupHistory[0]["ActionAtUtc"], CultureInfo.InvariantCulture)
                        .ToString("dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture);
                string approvalDate = statusClass == "completed" && latest != null
                    ? Convert.ToDateTime(latest["ActionAtUtc"], CultureInfo.InvariantCulture)
                        .ToString("dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture)
                    : "—";
                string remarks = latest == null || latest["Remarks"] == DBNull.Value
                    ? "—" : Convert.ToString(latest["Remarks"]);
                string officer = isCurrent
                    ? (String.IsNullOrWhiteSpace(assignedOfficer) ? "Role queue" : assignedOfficer)
                    : "—";
                timeline.Rows.Add(group, titles[group - 1], roles[group - 1], officer,
                    status, statusClass, submissionDate, approvalDate, remarks, actionHistory, isCurrent);
            }

            string pendingRole = currentGroup >= 1 && currentGroup <= roles.Length
                ? roles[currentGroup - 1] : String.Empty;
            TrackerCurrentStage.Text = HttpUtility.HtmlEncode(BuildWorkflowSummary(pendingRole));
            WorkflowTimeline.DataSource = timeline;
            WorkflowTimeline.DataBind();
        }

        private void BindFinalWorkflowTimeline(SqlConnection connection)
        {
            DataTable stages = new DataTable();
            using (SqlCommand command = new SqlCommand(
                @"SELECT s.StageId,s.StageOrder,s.StageName,s.ApproverRoleId,
                         progress.StageStatus,progress.StartedAtUtc,progress.CompletedAtUtc,
                         progress.Remarks,COALESCE(currentOfficer.FullName,stageOfficer.FullName) AS AssignedOfficer,
                         workflowRole.RoleCode
                  FROM dbo.WorkflowStages s
                  INNER JOIN dbo.TenderWorkflowStageProgress progress
                    ON progress.StageId=s.StageId AND progress.TenderId=@TenderId
                  LEFT JOIN dbo.Roles workflowRole ON workflowRole.RoleId=s.ApproverRoleId
                  LEFT JOIN dbo.Users stageOfficer ON stageOfficer.UserId=progress.AssignedUserId
                  LEFT JOIN dbo.TenderWorkflowAssignments assignment
                    ON assignment.TenderId=@TenderId AND assignment.StageId=s.StageId AND assignment.IsCurrent=1
                  LEFT JOIN dbo.Users currentOfficer ON currentOfficer.UserId=assignment.AssignedUserId
                  WHERE s.WorkflowVersion=2 AND s.IsActive=1
                  ORDER BY s.StageOrder,s.StageId;", connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                adapter.Fill(stages);
            }

            DataTable history = new DataTable();
            using (SqlCommand command = new SqlCommand(
                @"SELECT h.StageId,s.StageName,h.PreviousStatus,h.NewStatus,h.ActionName,h.Remarks,h.ActionAtUtc,
                         actor.FullName AS ActionBy,COALESCE(h.ActorRoleCode,role.RoleCode,role.RoleName) AS ActorRole
                  FROM dbo.TenderWorkflowHistory h
                  INNER JOIN dbo.Users actor ON actor.UserId=h.UserId
                  LEFT JOIN dbo.Roles role ON role.RoleId=h.RoleId
                  LEFT JOIN dbo.WorkflowStages s ON s.StageId=h.StageId
                  WHERE h.TenderId=@TenderId AND h.WorkflowVersion=2
                  ORDER BY h.ActionAtUtc,h.WorkflowHistoryId;", connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                adapter.Fill(history);
            }

            DataTable timeline = new DataTable();
            timeline.Columns.Add("StageNumber", typeof(int));
            timeline.Columns.Add("StageTitle", typeof(string));
            timeline.Columns.Add("ResponsibleRole", typeof(string));
            timeline.Columns.Add("AssignedOfficer", typeof(string));
            timeline.Columns.Add("Status", typeof(string));
            timeline.Columns.Add("StatusClass", typeof(string));
            timeline.Columns.Add("SubmissionDate", typeof(string));
            timeline.Columns.Add("ApprovalDate", typeof(string));
            timeline.Columns.Add("Remarks", typeof(string));
            timeline.Columns.Add("ActivitySummary", typeof(string));
            timeline.Columns.Add("ActionHistory", typeof(string));
            timeline.Columns.Add("HasReturned", typeof(bool));
            timeline.Columns.Add("IsCurrent", typeof(bool));

            for (int cardNumber = 1; cardNumber <= 6; cardNumber++)
            {
                timeline.Rows.Add(cardNumber, GetWorkflowCardTitle(cardNumber),
                    GetWorkflowCardRole(cardNumber), "—", "Locked", "locked",
                    "—", "—", "—", String.Empty, String.Empty, false, false);
            }

            int currentStageId = 0;
            using (SqlCommand command = new SqlCommand(
                @"SELECT StageId FROM dbo.TenderWorkflowAssignments
                  WHERE TenderId=@TenderId AND IsCurrent=1;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                object value = command.ExecuteScalar();
                if (value != null && value != DBNull.Value)
                    currentStageId = Convert.ToInt32(value, CultureInfo.InvariantCulture);
            }

            int currentCardNumber = 0;
            DateTime?[] startedAtByCard = new DateTime?[6];
            DateTime?[] completedAtByCard = new DateTime?[6];
            for (int index = 0; index < stages.Rows.Count; index++)
            {
                DataRow stage = stages.Rows[index];
                int stageId = Convert.ToInt32(stage["StageId"], CultureInfo.InvariantCulture);
                int cardNumber = GetWorkflowCardNumber(Convert.ToString(stage["StageName"]));
                if (cardNumber < 1 || cardNumber > 6)
                    continue;

                DataRow card = timeline.Rows[cardNumber - 1];
                string stageStatus = Convert.ToString(stage["StageStatus"]);
                bool isCurrent = stageId == currentStageId;
                if (isCurrent)
                    currentCardNumber = cardNumber;

                string activitySummary = Convert.ToString(card["ActivitySummary"]);
                string activity = GetWorkflowStageTitle(Convert.ToString(stage["StageName"])) +
                    ": " + GetWorkflowStageStatusTitle(stageStatus);
                card["ActivitySummary"] = activitySummary.Length == 0
                    ? activity : activitySummary + Environment.NewLine + activity;

                if (stage["StartedAtUtc"] != DBNull.Value)
                {
                    DateTime startedAt = Convert.ToDateTime(stage["StartedAtUtc"], CultureInfo.InvariantCulture);
                    DateTime? previousStart = startedAtByCard[cardNumber - 1];
                    if (!previousStart.HasValue || startedAt < previousStart.Value)
                        startedAtByCard[cardNumber - 1] = startedAt;
                }
                if (stage["CompletedAtUtc"] != DBNull.Value)
                {
                    DateTime completedAt = Convert.ToDateTime(stage["CompletedAtUtc"], CultureInfo.InvariantCulture);
                    DateTime? previousCompletion = completedAtByCard[cardNumber - 1];
                    if (!previousCompletion.HasValue || completedAt > previousCompletion.Value)
                        completedAtByCard[cardNumber - 1] = completedAt;
                }

                string assignedOfficer = stage["AssignedOfficer"] == DBNull.Value ||
                    String.IsNullOrWhiteSpace(Convert.ToString(stage["AssignedOfficer"]))
                    ? "—" : Convert.ToString(stage["AssignedOfficer"]);
                if (isCurrent || String.Equals(Convert.ToString(card["AssignedOfficer"]), "—", StringComparison.Ordinal))
                    card["AssignedOfficer"] = assignedOfficer;

                string stageRemarks = stage["Remarks"] == DBNull.Value
                    ? String.Empty : Convert.ToString(stage["Remarks"]).Trim();
                if (stageRemarks.Length > 0)
                {
                    string remarks = Convert.ToString(card["Remarks"]);
                    string line = GetWorkflowStageTitle(Convert.ToString(stage["StageName"])) +
                        ": " + stageRemarks;
                    card["Remarks"] = remarks == "—"
                        ? line : remarks + Environment.NewLine + line;
                }
                if (isCurrent)
                    card["IsCurrent"] = true;
                if (String.Equals(stageStatus, "Returned", StringComparison.Ordinal) ||
                    String.Equals(stageStatus, "Rejected", StringComparison.Ordinal))
                    card["HasReturned"] = true;

                string actionHistory = Convert.ToString(card["ActionHistory"]);

                foreach (DataRow entry in history.Rows)
                {
                    if (entry["StageId"] == DBNull.Value ||
                        Convert.ToInt32(entry["StageId"], CultureInfo.InvariantCulture) != stageId)
                        continue;

                    string actionDate = Convert.ToDateTime(entry["ActionAtUtc"], CultureInfo.InvariantCulture)
                        .ToString("dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture);
                    string stageTitle = GetWorkflowStageTitle(Convert.ToString(entry["StageName"]));
                    string previousStatus = entry["PreviousStatus"] == DBNull.Value
                        ? "—" : Convert.ToString(entry["PreviousStatus"]);
                    string line = actionDate + " — " + stageTitle + " — " +
                        Convert.ToString(entry["ActionName"]) + " by " +
                        Convert.ToString(entry["ActionBy"]) + " (" +
                        Convert.ToString(entry["ActorRole"]) + ") [" + previousStatus +
                        " -> " + Convert.ToString(entry["NewStatus"]) + "]";
                    if (entry["Remarks"] != DBNull.Value &&
                        !String.IsNullOrWhiteSpace(Convert.ToString(entry["Remarks"])))
                        line += ": " + Convert.ToString(entry["Remarks"]);
                    actionHistory += (actionHistory.Length == 0 ? String.Empty : Environment.NewLine) + line;
                }
                card["ActionHistory"] = actionHistory;
            }

            for (int cardIndex = 0; cardIndex < timeline.Rows.Count; cardIndex++)
            {
                DataRow card = timeline.Rows[cardIndex];
                int cardNumber = Convert.ToInt32(card["StageNumber"], CultureInfo.InvariantCulture);
                bool isCurrent = Convert.ToBoolean(card["IsCurrent"], CultureInfo.InvariantCulture);
                string status;
                string statusClass;
                if (String.Equals(TenderStatus, "Completed", StringComparison.OrdinalIgnoreCase))
                {
                    status = "Completed";
                    statusClass = "completed";
                }
                else if (isCurrent)
                {
                    status = "Current";
                    statusClass = "current";
                }
                else if (Convert.ToBoolean(card["HasReturned"], CultureInfo.InvariantCulture))
                {
                    status = "Returned";
                    statusClass = "returned";
                }
                else if (currentCardNumber > 0 && cardNumber < currentCardNumber)
                {
                    status = "Completed";
                    statusClass = "completed";
                }
                else if (currentCardNumber > 0 && cardNumber == currentCardNumber + 1)
                {
                    status = "Pending";
                    statusClass = "pending";
                }
                else
                {
                    status = "Locked";
                    statusClass = "locked";
                }
                card["Status"] = status;
                card["StatusClass"] = statusClass;
                card["SubmissionDate"] = startedAtByCard[cardIndex].HasValue
                    ? startedAtByCard[cardIndex].Value.ToString(
                        "dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture)
                    : "—";
                card["ApprovalDate"] = completedAtByCard[cardIndex].HasValue
                    ? completedAtByCard[cardIndex].Value.ToString(
                        "dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture)
                    : "—";
            }

            string pendingRole = currentCardNumber > 0
                ? GetWorkflowCardRole(currentCardNumber) : String.Empty;
            TrackerCurrentStage.Text = HttpUtility.HtmlEncode(BuildWorkflowSummary(pendingRole));
            WorkflowTimeline.DataSource = timeline;
            WorkflowTimeline.DataBind();
        }

        private string BuildWorkflowSummary(string pendingRole)
        {
            int elapsedDays = Math.Max(0, (DateTime.Today - TenderCreatedAt.Date).Days);
            string age = elapsedDays.ToString(CultureInfo.InvariantCulture) +
                (elapsedDays == 1 ? " day" : " days") + " since tender creation";

            if (String.Equals(TenderStatus, "Completed", StringComparison.OrdinalIgnoreCase))
                return "TENDER PROCESS COMPLETED · " + age;

            return String.IsNullOrWhiteSpace(pendingRole)
                ? "APPLICATION PENDING · " + age
                : "APPLICATION PENDING WITH " + pendingRole + " · " + age;
        }

        private void BindFinalAwardRecords(SqlConnection connection)
        {
            FinalAwardSummaryPanel.Visible = IsFinalWorkflow &&
                String.Equals(TenderStatus, "Completed", StringComparison.OrdinalIgnoreCase);
            if (!FinalAwardSummaryPanel.Visible)
                return;

            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) a.Decision,a.ApprovedAmount,a.ApprovedAtUtc,a.Remarks,u.FullName
                  FROM dbo.TenderFinancialApprovals a
                  INNER JOIN dbo.Users u ON u.UserId=a.ApprovedBy
                  WHERE a.TenderId=@TenderId
                  ORDER BY a.ApprovedAtUtc DESC,a.FinancialApprovalId DESC;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        FinancialApprovalSummary.Text = ModuleDb.Html(reader["Decision"]) +
                            " by " + ModuleDb.Html(reader["FullName"]) + " on " +
                            Convert.ToDateTime(reader["ApprovedAtUtc"], CultureInfo.InvariantCulture)
                                .ToString("dd MMM yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture) +
                            (reader["ApprovedAmount"] == DBNull.Value ? String.Empty :
                                " · Approved amount: " + ModuleDb.Html(
                                    Convert.ToDecimal(reader["ApprovedAmount"], CultureInfo.InvariantCulture)
                                        .ToString("N2", CultureInfo.CurrentCulture))) +
                            (reader["Remarks"] == DBNull.Value ? String.Empty :
                                " · " + ModuleDb.Html(reader["Remarks"]));
                    }
                    else
                    {
                        FinancialApprovalSummary.Text = "No financial approval record is available.";
                    }
                }
            }

            using (SqlCommand command = new SqlCommand(
                @"SELECT b.FinancialBidId,c.Name AS BidderName,b.BidAmount,b.Rank,b.Status,
                         CASE WHEN b.FinancialBidId=latest.SelectedFinancialBidId THEN N'Selected' ELSE N'Not selected' END AS AwardStatus
                  FROM dbo.FinancialBid b
                  INNER JOIN dbo.Contractors c ON c.ContractorId=b.ContractorId
                  OUTER APPLY
                  (
                      SELECT TOP (1) a.SelectedFinancialBidId
                      FROM dbo.TenderFinancialApprovals a
                      WHERE a.TenderId=b.TenderId AND a.Decision=N'Approved'
                      ORDER BY a.ApprovedAtUtc DESC,a.FinancialApprovalId DESC
                  ) latest
                  WHERE b.TenderId=@TenderId
                  ORDER BY CASE WHEN b.Rank IS NULL THEN 2147483647 ELSE b.Rank END,b.BidAmount,b.FinancialBidId;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    DataTable bids = new DataTable();
                    adapter.Fill(bids);
                    FinalFinancialBidsGrid.DataSource = bids;
                    FinalFinancialBidsGrid.DataBind();
                }
            }

            using (SqlCommand command = new SqlCommand(
                @"SELECT N'Work Order' AS DocumentTitle,d.FileName,d.GeneratedAtUtc,
                         d.GeneratedDocumentId,CAST(NULL AS bigint) AS FinancialBidDocumentId
                  FROM dbo.TenderGeneratedDocuments d
                  WHERE d.TenderId=@TenderId AND d.DocumentKind=N'WorkOrder'
                  UNION ALL
                  SELECT N'Tender Agreement',d.FileName,d.GeneratedAtUtc,
                         d.GeneratedDocumentId,CAST(NULL AS bigint)
                  FROM dbo.TenderGeneratedDocuments d
                  WHERE d.TenderId=@TenderId AND d.DocumentKind=N'Agreement'
                  UNION ALL
                  SELECT N'Final BOQ',d.FileName,d.GeneratedAtUtc,
                         d.GeneratedDocumentId,CAST(NULL AS bigint)
                  FROM dbo.TenderGeneratedDocuments d
                  WHERE d.TenderId=@TenderId AND d.DocumentKind=N'BOQ'
                  UNION ALL
                  SELECT N'Financial Bid Comparison',d.FileName,d.UploadedAtUtc,
                         CAST(NULL AS bigint),d.FinancialBidDocumentId
                  FROM dbo.TenderFinancialBidDocuments d
                  INNER JOIN dbo.FinancialBid b ON b.FinancialBidId=d.FinancialBidId
                  WHERE b.TenderId=@TenderId
                  ORDER BY GeneratedAtUtc,DocumentTitle;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    DataTable documents = new DataTable();
                    adapter.Fill(documents);
                    documents.Columns.Add("DownloadUrl", typeof(string));
                    foreach (DataRow document in documents.Rows)
                    {
                        if (document["GeneratedDocumentId"] != DBNull.Value)
                        {
                            document["DownloadUrl"] = ResolveUrl("~/Pages/DocumentDownload.aspx?generatedDocumentId=" +
                                Convert.ToInt64(document["GeneratedDocumentId"], CultureInfo.InvariantCulture)
                                    .ToString(CultureInfo.InvariantCulture));
                        }
                        else if (document["FinancialBidDocumentId"] != DBNull.Value)
                        {
                            document["DownloadUrl"] = ResolveUrl("~/Pages/DocumentDownload.aspx?financialBidDocumentId=" +
                                Convert.ToInt64(document["FinancialBidDocumentId"], CultureInfo.InvariantCulture)
                                    .ToString(CultureInfo.InvariantCulture));
                        }
                    }
                    FinalDocumentsGrid.DataSource = documents;
                    FinalDocumentsGrid.DataBind();
                }
            }

            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) w.OrderNo,w.IssueDate,w.Amount,w.WorkDescription,w.AuthorizedSignatory,c.Name AS ContractorName
                  FROM dbo.WorkOrder w
                  INNER JOIN dbo.Contractors c ON c.ContractorId=w.ContractorId
                  WHERE w.TenderId=@TenderId
                  ORDER BY w.CreatedDate DESC,w.WorkOrderId DESC;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    WorkOrderSummary.Text = reader.Read()
                        ? ModuleDb.Html(reader["OrderNo"]) + " · " +
                          Convert.ToDateTime(reader["IssueDate"], CultureInfo.InvariantCulture)
                              .ToString("dd MMM yyyy", CultureInfo.InvariantCulture) + " · " +
                          ModuleDb.Html(reader["ContractorName"]) + " · INR " +
                          Convert.ToDecimal(reader["Amount"], CultureInfo.InvariantCulture)
                              .ToString("N2", CultureInfo.CurrentCulture) + " · " +
                          ModuleDb.Html(reader["WorkDescription"]) + " · Authorized by " +
                          ModuleDb.Html(reader["AuthorizedSignatory"])
                        : "No work order record is available.";
                }
            }

            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) a.AgreementNo,a.AgreementDate,a.ApprovedAmount,c.Name AS ContractorName,
                         a.TermsAndConditions
                  FROM dbo.Agreement a
                  INNER JOIN dbo.Contractors c ON c.ContractorId=a.ContractorId
                  WHERE a.TenderId=@TenderId
                  ORDER BY a.CreatedDate DESC,a.AgreementId DESC;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    AgreementSummary.Text = reader.Read()
                        ? ModuleDb.Html(reader["AgreementNo"]) + " · " +
                          Convert.ToDateTime(reader["AgreementDate"], CultureInfo.InvariantCulture)
                              .ToString("dd MMM yyyy", CultureInfo.InvariantCulture) + " · " +
                          ModuleDb.Html(reader["ContractorName"]) + " · INR " +
                          Convert.ToDecimal(reader["ApprovedAmount"], CultureInfo.InvariantCulture)
                              .ToString("N2", CultureInfo.CurrentCulture) + " · " +
                          ModuleDb.Html(reader["TermsAndConditions"])
                        : "No tender agreement record is available.";
                }
            }
        }

        private static int GetWorkflowCardNumber(string stageName)
        {
            switch (stageName)
            {
                case "Final_JE_SubmitTender":
                    return 1;
                case "Final_Cell_InitialTenderDocumentVerification":
                case "Final_Cell_CompleteSecondaryVerification":
                case "Final_Cell_CreateShortfall":
                case "Final_JE_ApproveShortfall":
                case "Final_Contractor_SubmitShortfall":
                case "Final_Cell_ClearShortfall":
                case "Final_Cell_ResumeVerification":
                    return 2;
                case "Final_JE_SecondLevelTenderDocumentVerification":
                case "Final_JE_PublishTender":
                case "Final_JE_OpenTechnicalBids":
                case "Final_JE_CompletePrimaryVerification":
                case "Final_JE_ForwardToTenderCell":
                case "Final_JE_CorrectTenderDocuments":
                    return 3;
                case "Final_Samiti_ApproveFinancialOpening":
                case "Final_Cell_ReverifyRejectedOpening":
                case "Final_JE_ReviewFinancialOpeningRejection":
                    return 4;
                case "Final_JE_OpenFinancialBids":
                    return 5;
                case "Final_Auditor_ApproveFinancialBids":
                case "Final_JE_ResubmitFinancialApproval":
                case "Final_JE_StartWorkOrder":
                case "Final_JE_GenerateWorkOrder":
                case "Final_JE_StartAgreement":
                case "Final_JE_GenerateAgreement":
                case "Final_JE_CompleteTender":
                    return 6;
                default:
                    return 0;
            }
        }

        private static string GetWorkflowCardTitle(int cardNumber)
        {
            switch (cardNumber)
            {
                case 1: return "Tender Creation";
                case 2: return "Document Upload, Verification & Publication Details";
                case 3: return "Document Reverification";
                case 4: return "Financial Bid Opening Approval";
                case 5: return "Financial Data Entry";
                case 6: return "Chief Audit Approval & Final Processing";
                default: return String.Empty;
            }
        }

        private static string GetWorkflowCardRole(int cardNumber)
        {
            switch (cardNumber)
            {
                case 1:
                case 3:
                case 5:
                    return "JE";
                case 2:
                    return "Tender Cell";
                case 4:
                    return "Nivida Samiti Adhyaksha";
                case 6:
                    return "Chief Audit / JE";
                default:
                    return String.Empty;
            }
        }

        private static string GetWorkflowStageTitle(string stageName)
        {
            switch (stageName)
            {
                case "Final_JE_SubmitTender": return "Tender creation and submission";
                case "Final_Cell_InitialTenderDocumentVerification": return "Document upload and Tender Cell verification";
                case "Final_JE_SecondLevelTenderDocumentVerification": return "JE second-level document verification";
                case "Final_JE_ReviewFinancialOpeningRejection": return "JE review of financial-opening return";
                case "Final_JE_PublishTender": return "Tender publication";
                case "Final_JE_OpenTechnicalBids": return "Technical bid opening";
                case "Final_JE_CompletePrimaryVerification": return "Initial technical verification";
                case "Final_JE_ForwardToTenderCell": return "Forward for Tender Cell verification";
                case "Final_Cell_CompleteSecondaryVerification": return "Tender Cell second verification";
                case "Final_Cell_CreateShortfall": return "Conditional shortfall management";
                case "Final_JE_ApproveShortfall": return "Shortfall approval";
                case "Final_Contractor_SubmitShortfall": return "Contractor shortfall submission";
                case "Final_Cell_ClearShortfall": return "Shortfall reverification";
                case "Final_Cell_ResumeVerification": return "Complete document reverification";
                case "Final_Samiti_ApproveFinancialOpening": return "Financial bid opening";
                case "Final_Cell_ReverifyRejectedOpening": return "Financial opening correction";
                case "Final_JE_OpenFinancialBids": return "JE financial bid data entry";
                case "Final_Auditor_ApproveFinancialBids": return "Chief Audit financial bid approval";
                case "Final_JE_ResubmitFinancialApproval": return "JE financial data correction";
                case "Final_JE_StartWorkOrder":
                case "Final_JE_GenerateWorkOrder": return "Work Order";
                case "Final_JE_StartAgreement":
                case "Final_JE_GenerateAgreement": return "Tender Agreement";
                case "Final_JE_CompleteTender": return "Tender completion";
                case "Final_JE_CorrectTenderDocuments": return "JE document correction";
                default:
                    return (stageName ?? String.Empty).Replace("Final_", String.Empty)
                        .Replace('_', ' ').Trim();
            }
        }

        private static string GetWorkflowRoleTitle(string roleCode)
        {
            switch (roleCode)
            {
                case "JE": return "Junior Engineer (JE)";
                case "TENDER_CELL": return "Nivida Kakas / Tender Cell";
                case "CHAIRMAN": return "Nivida Samiti Adhyaksha";
                case "DIRECTOR_AUDITOR": return "Chief Audit";
                case "CONTRACTOR": return "Contractor";
                default: return String.IsNullOrWhiteSpace(roleCode) ? "—" : roleCode;
            }
        }

        private static string GetWorkflowStageStatusTitle(string stageStatus)
        {
            switch (stageStatus)
            {
                case "In Progress": return "In Progress";
                case "Not Applicable": return "Not Applicable";
                case "Conditional": return "Conditional";
                case "Not Started": return "Not Started";
                default: return stageStatus;
            }
        }

        private static string GetWorkflowStageStatusClass(string stageStatus, bool isCurrent)
        {
            if (isCurrent || String.Equals(stageStatus, "In Progress", StringComparison.Ordinal))
                return "current";
            if (String.Equals(stageStatus, "Completed", StringComparison.Ordinal))
                return "completed";
            if (String.Equals(stageStatus, "Returned", StringComparison.Ordinal) ||
                String.Equals(stageStatus, "Rejected", StringComparison.Ordinal))
                return "returned";
            if (String.Equals(stageStatus, "Conditional", StringComparison.Ordinal))
                return "shortfall";
            return "upcoming";
        }

        private void BindDocumentShortfallSummary(SqlConnection connection)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT TOP (1) sf.RaisedAtUtc,sf.DeadlineAtUtc,sf.Remarks,sf.RequiredDocuments,
                         sf.ResolutionStatus,sf.ResubmittedAtUtc,raiser.FullName AS RaisedBy
                  FROM dbo.TenderDocumentShortfalls sf
                  INNER JOIN dbo.Users raiser ON raiser.UserId=sf.RaisedBy
                  WHERE sf.TenderId=@TenderId
                  ORDER BY sf.RaisedAtUtc DESC,sf.TenderDocumentShortfallId DESC;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read())
                    {
                        CurrentDocumentShortfallPanel.Visible = false;
                        return;
                    }

                    CurrentDocumentShortfallPanel.Visible = true;
                    DocumentShortfallSummary.Text =
                        "<strong>DOCUMENT SHORTFALL RAISED</strong><dl>" +
                        "<dt>Raised by</dt><dd>" + HttpUtility.HtmlEncode(Convert.ToString(reader["RaisedBy"])) +
                        "</dd><dt>Raised date</dt><dd>" +
                        HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(reader["RaisedAtUtc"])) +
                        " IST</dd><dt>Deadline (3 days)</dt><dd>" +
                        HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(reader["DeadlineAtUtc"])) +
                        " IST</dd><dt>Current status</dt><dd>" +
                        HttpUtility.HtmlEncode(Convert.ToString(reader["ResolutionStatus"])) +
                        "</dd><dt>JE resubmission</dt><dd>" +
                        (reader["ResubmittedAtUtc"] == DBNull.Value ? "Pending" :
                            HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(reader["ResubmittedAtUtc"])) + " IST") +
                        "</dd><dt>Required documents</dt><dd>" +
                        HttpUtility.HtmlEncode(Convert.ToString(reader["RequiredDocuments"])) +
                        "</dd><dt>Remarks</dt><dd>" +
                        HttpUtility.HtmlEncode(Convert.ToString(reader["Remarks"])) +
                        "</dd></dl>";
                }
            }
        }

        private static int TimelineGroupForStage(string stageName)
        {
            if (String.IsNullOrWhiteSpace(stageName)) return 0;
            if (stageName == "Final_JE_SubmitTender") return 1;
            if (stageName == "Final_Cell_InitialTenderDocumentVerification" ||
                stageName == "Final_JE_CorrectTenderDocuments") return 2;
            if (stageName == "Final_JE_PublishTender" ||
                stageName == "Final_JE_OpenTechnicalBids" ||
                stageName == "Final_JE_CompletePrimaryVerification" ||
                stageName == "Final_JE_ForwardToTenderCell" ||
                stageName == "Final_Cell_CompleteSecondaryVerification" ||
                stageName == "Final_Cell_CreateShortfall" ||
                stageName == "Final_JE_ApproveShortfall" ||
                stageName == "Final_Contractor_SubmitShortfall" ||
                stageName == "Final_Cell_ClearShortfall" ||
                stageName == "Final_Cell_ResumeVerification" ||
                stageName == "Final_Cell_ReverifyRejectedOpening")
                return 3;
            if (stageName == "Final_Samiti_ApproveFinancialOpening") return 4;
            if (stageName == "Final_JE_OpenFinancialBids" ||
                stageName == "Final_JE_ResubmitFinancialApproval")
                return 5;
            if (stageName == "Final_Auditor_ApproveFinancialBids") return 6;
            if (stageName != null && stageName.StartsWith("Final_JE_", StringComparison.Ordinal) &&
                (stageName.IndexOf("WorkOrder", StringComparison.Ordinal) >= 0 ||
                 stageName.IndexOf("Agreement", StringComparison.Ordinal) >= 0 ||
                 stageName == "Final_JE_CompleteTender"))
                return 7;
            return 0;
        }

        private static int TimelineGroupForStatus(string status)
        {
            if (String.IsNullOrWhiteSpace(status)) return 0;
            if (status == "Draft" || status == "Submitted")
                return 1;
            if (status.IndexOf("Pending JE Document Correction", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Pending Tender Cell Verification", StringComparison.OrdinalIgnoreCase) >= 0)
                return 2;
            if (status == "Tender Published" ||
                status.IndexOf("Primary Verification", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Tender Cell Verification", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Shortfall", StringComparison.OrdinalIgnoreCase) >= 0)
                return 3;
            if (status.IndexOf("Financial Bid Opening", StringComparison.OrdinalIgnoreCase) >= 0)
                return 4;
            if (status.IndexOf("Final Financial Approval Rejected", StringComparison.OrdinalIgnoreCase) >= 0)
                return 5;
            if (status.IndexOf("Tender Cell", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Shortfall", StringComparison.OrdinalIgnoreCase) >= 0)
                return 3;
            if (status.IndexOf("Final Financial Approval Pending", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Final Financial Approval Completed", StringComparison.OrdinalIgnoreCase) >= 0)
                return 6;
            if (status.IndexOf("Financial Approval", StringComparison.OrdinalIgnoreCase) >= 0)
                return 5;
            if (status.IndexOf("Work Order", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status.IndexOf("Agreement", StringComparison.OrdinalIgnoreCase) >= 0 ||
                status == "Completed")
                return 7;
            return 0;
        }

        private void DenyTenderAccess(SqlConnection connection)
        {
            bool exists;
            using (SqlCommand command = new SqlCommand(
                "SELECT CASE WHEN EXISTS(SELECT 1 FROM dbo.Tender WHERE TenderId=@TenderId AND IsDeleted=0) THEN 1 ELSE 0 END;",
                connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                exists = Convert.ToInt32(command.ExecuteScalar(), CultureInfo.InvariantCulture) == 1;
            }

            if (exists && CurrentUserId > 0 && !HasAnyRole("Contractor"))
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                ShowError("Your account is not authorized to view this tender based on its department or current workflow assignment.");
                return;
            }

            Response.StatusCode = 404;
            Response.TrySkipIisCustomErrors = true;
            ShowError("This tender is not available.");
        }

        private void BindRequirementDocumentAttachments(SqlConnection connection)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT d.DocumentId,COALESCE(dt.TypeName,d.DocumentType) AS DocumentType,d.FileName
                  FROM dbo.TenderDocuments d
                  LEFT JOIN dbo.DocumentTypes dt ON dt.DocumentTypeId=d.DocumentTypeId
                  WHERE d.TenderId=@TenderId AND d.IsDeleted=0
                    AND COALESCE(dt.TypeName,d.DocumentType) IN
                        (N'Scope of Work',N'Technical Requirements',N'Financial Requirements')
                  ORDER BY d.UploadedDate DESC,d.DocumentId DESC;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    HashSet<string> linkedTypes = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    while (reader.Read())
                    {
                        string documentType = Convert.ToString(reader["DocumentType"]).Trim();
                        if (!linkedTypes.Add(documentType)) continue;

                        int documentId = Convert.ToInt32(reader["DocumentId"], CultureInfo.InvariantCulture);
                        string fileName = Path.GetFileName(Convert.ToString(reader["FileName"]));
                        switch (documentType.ToLowerInvariant())
                        {
                            case "scope of work":
                                SetRequirementDocumentAttachment(ScopeOfWorkAttachmentPanel,
                                    ScopeOfWorkAttachmentStatus,
                                    ScopeOfWorkAttachmentViewLink, ScopeOfWorkAttachmentDownloadLink,
                                    documentId, fileName, "Scope of Work");
                                break;
                            case "technical requirements":
                                SetRequirementDocumentAttachment(TechnicalRequirementsAttachmentPanel,
                                    TechnicalRequirementsAttachmentStatus,
                                    TechnicalRequirementsAttachmentViewLink, TechnicalRequirementsAttachmentDownloadLink,
                                    documentId, fileName, "Technical Requirements");
                                break;
                            case "financial requirements":
                                SetRequirementDocumentAttachment(FinancialRequirementsAttachmentPanel,
                                    FinancialRequirementsAttachmentStatus,
                                    FinancialRequirementsAttachmentViewLink, FinancialRequirementsAttachmentDownloadLink,
                                    documentId, fileName, "Financial Requirements");
                                break;
                        }
                    }
                }
            }
        }

        private void SetRequirementDocumentAttachment(Panel panel, Literal status, HyperLink viewLink,
            HyperLink downloadLink, int documentId, string fileName, string documentType)
        {
            string documentUrl = ResolveUrl("~/Pages/DocumentDownload.aspx?id=" +
                documentId.ToString(CultureInfo.InvariantCulture));
            panel.Visible = true;
            status.Visible = false;
            viewLink.Text = HttpUtility.HtmlEncode(fileName);
            viewLink.NavigateUrl = documentUrl + "&preview=true";
            viewLink.Visible = true;
            downloadLink.NavigateUrl = documentUrl;
            downloadLink.Visible = true;
            downloadLink.Attributes["aria-label"] = "Download " + documentType + " document";
            downloadLink.Attributes["title"] = "Download " + documentType + " document";
        }

        private void BindTenderDocuments(SqlConnection connection)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT d.DocumentId,d.DocumentTypeId,COALESCE(dt.TypeName,d.DocumentType) AS DocumentType,
                         d.DocumentName,d.DocumentDescription,d.FileName,d.FilePath,d.FileExtension,d.FileSizeBytes,
                         d.Remarks,d.UploadedDate,
                         uploader.FullName AS UploadedBy,
                         CASE WHEN je.VerificationHistoryId IS NOT NULL THEN je.VerificationStatus
                              WHEN d.VerifiedAtUtc IS NOT NULL THEN COALESCE(d.VerificationStatus,N'Pending')
                              ELSE N'Pending' END AS JeVerificationStatus,
                         CASE WHEN cell.VerificationHistoryId IS NOT NULL THEN cell.VerificationStatus
                              ELSE N'Pending' END AS CellVerificationStatus,
                         COALESCE(cellReviewer.FullName,jeReviewer.FullName,legacyReviewer.FullName,N'Not reviewed') AS VerifiedBy,
                         COALESCE(cell.ReviewedAtUtc,je.ReviewedAtUtc,d.VerifiedAtUtc) AS VerifiedAtUtc
                  FROM dbo.TenderDocuments d
                  LEFT JOIN dbo.DocumentTypes dt ON dt.DocumentTypeId=d.DocumentTypeId
                  LEFT JOIN dbo.Users uploader ON uploader.UserId=d.UploadedBy
                  LEFT JOIN dbo.Users legacyReviewer ON legacyReviewer.UserId=d.VerifiedBy
                  OUTER APPLY
                  (
                      SELECT TOP (1) h.VerificationHistoryId,h.VerificationStatus,h.ReviewerId,h.ReviewedAtUtc
                      FROM dbo.TenderRequirementVerificationHistory h
                      WHERE h.TenderId=d.TenderId AND h.DocumentId=d.DocumentId AND h.ReviewStage=N'JE'
                        AND h.DocumentRevision=d.DocumentRevision
                      ORDER BY h.ReviewedAtUtc DESC,h.VerificationHistoryId DESC
                  ) je
                  LEFT JOIN dbo.Users jeReviewer ON jeReviewer.UserId=je.ReviewerId
                  OUTER APPLY
                  (
                      SELECT TOP (1) h.VerificationHistoryId,h.VerificationStatus,h.ReviewerId,h.ReviewedAtUtc
                      FROM dbo.TenderRequirementVerificationHistory h
                      WHERE h.TenderId=d.TenderId AND h.DocumentId=d.DocumentId AND h.ReviewStage=N'TENDER_CELL'
                        AND h.DocumentRevision=d.DocumentRevision
                      ORDER BY h.ReviewedAtUtc DESC,h.VerificationHistoryId DESC
                  ) cell
                  LEFT JOIN dbo.Users cellReviewer ON cellReviewer.UserId=cell.ReviewerId
                  WHERE d.TenderId=@TenderId AND d.IsDeleted=0
                  ORDER BY d.UploadedDate,d.DocumentId;", connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                DataTable documents = new DataTable();
                using (SqlDataAdapter adapter = new SqlDataAdapter(command)) adapter.Fill(documents);
                documents.Columns.Add("DocumentStatus", typeof(string));
                documents.Columns.Add("VerificationStatus", typeof(string));
                foreach (DataRow document in documents.Rows)
                {
                    string fullPath;
                    string error = TenderLifecycleFiles.ValidateStoredTenderDocument(this,
                        Convert.ToString(document["FilePath"]),
                        Convert.ToString(document["FileName"]),
                        Convert.ToString(document["FileExtension"]),
                        document["FileSizeBytes"] == DBNull.Value
                            ? (long?)null
                            : Convert.ToInt64(document["FileSizeBytes"], CultureInfo.InvariantCulture),
                        out fullPath);
                    document["DocumentStatus"] = error ?? "Valid";
                    document["VerificationStatus"] = "JE: " +
                        Convert.ToString(document["JeVerificationStatus"]) + " / Tender Cell: " +
                        Convert.ToString(document["CellVerificationStatus"]);
                }
                DocumentsGrid.DataSource = documents;
                DocumentsGrid.DataBind();
            }
        }

        private void BindDocumentFileHistory(SqlConnection connection)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT h.FileHistoryId,h.DocumentName,h.DocumentRevision,h.FileName,
                         uploader.FullName AS UploadedBy,h.UploadedDate,h.ActionName,
                         actor.FullName AS ActionBy,h.ActionAtUtc
                  FROM dbo.TenderDocumentFileHistory h
                  INNER JOIN dbo.Users uploader ON uploader.UserId=h.UploadedBy
                  INNER JOIN dbo.Users actor ON actor.UserId=h.ActionBy
                  WHERE h.TenderId=@TenderId
                  ORDER BY h.ActionAtUtc DESC,h.FileHistoryId DESC;", connection))
            using (SqlDataAdapter adapter = new SqlDataAdapter(command))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                DataTable history = new DataTable();
                adapter.Fill(history);
                DocumentVersionHistoryGrid.DataSource = history;
                DocumentVersionHistoryGrid.DataBind();
                DocumentVersionHistoryPanel.Visible = history.Rows.Count > 0;
            }
        }

        protected void DocumentsGrid_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;
            Literal serial = e.Row.FindControl("DocumentSerial") as Literal;
            if (serial != null)
                serial.Text = (DocumentsGrid.PageIndex * DocumentsGrid.PageSize + e.Row.RowIndex + 1)
                    .ToString(CultureInfo.InvariantCulture);
        }

        protected void DocumentsGrid_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            DocumentsGrid.PageIndex = e.NewPageIndex;
            LoadTender();
        }

        protected void DocumentsGrid_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "EditDocument" && e.CommandName != "ReplaceDocument" &&
                e.CommandName != "DeleteDocument") return;
            if (!RequireTenderAccess() || !CanManageTenderDocuments())
            {
                ShowError("Your role is not authorized to manage documents for this tender.");
                return;
            }

            int documentId;
            if (!Int32.TryParse(Convert.ToString(e.CommandArgument, CultureInfo.InvariantCulture), out documentId) ||
                documentId <= 0)
            {
                ShowError("The selected document is invalid.");
                return;
            }

            if (e.CommandName == "DeleteDocument")
            {
                DeleteTenderDocument(documentId);
                return;
            }

            LoadDocumentForEdit(documentId, e.CommandName == "ReplaceDocument");
        }

        protected void ShowDocumentFormButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess() || !CanUploadTenderDocuments()) return;
            ResetDocumentForm();
            DocumentFormTitle.Text = "Add tender document";
            DocumentFilePanel.Visible = true;
            DocumentFormPanel.Visible = true;
        }

        protected void CancelDocumentFormButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess() || !CanUploadTenderDocuments()) return;
            ResetDocumentForm();
            DocumentFormPanel.Visible = false;
        }

        private void LoadDocumentForEdit(int documentId, bool replaceFile)
        {
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlCommand command = new SqlCommand(
                    @"SELECT d.DocumentName,d.DocumentDescription,d.Remarks
                      FROM dbo.TenderDocuments d
                      WHERE d.DocumentId=@DocumentId AND d.TenderId=@TenderId AND d.IsDeleted=0;", connection))
                {
                    ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, documentId);
                    ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            ShowError("The selected document no longer exists on this tender.");
                            return;
                        }
                        DocumentNameText.Text = Convert.ToString(reader["DocumentName"]);
                        DocumentDescriptionText.Text = reader["DocumentDescription"] == DBNull.Value
                            ? String.Empty
                            : Convert.ToString(reader["DocumentDescription"]);
                        DocumentRemarksText.Text = reader["Remarks"] == DBNull.Value
                            ? String.Empty
                            : Convert.ToString(reader["Remarks"]);
                    }
                }
                EditingDocumentId.Value = documentId.ToString(CultureInfo.InvariantCulture);
                ReplacingDocumentFile.Value = replaceFile ? "true" : "false";
                DocumentFormTitle.Text = replaceFile ? "Replace tender document file" : "Edit tender document details";
                DocumentFilePanel.Visible = replaceFile;
                DocumentFormPanel.Visible = true;
                UploadButton.Text = replaceFile ? "Save replacement" : "Save changes";
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "Tender document details could not be loaded for editing.", ex);
                ShowError("The selected document could not be loaded for editing.");
            }
        }

        private void ResetDocumentForm()
        {
            EditingDocumentId.Value = String.Empty;
            ReplacingDocumentFile.Value = "false";
            DocumentNameText.Text = String.Empty;
            DocumentDescriptionText.Text = String.Empty;
            DocumentRemarksText.Text = String.Empty;
            DocumentFilePanel.Visible = true;
            UploadButton.Text = "Save document";
        }

        private static string FormatMoney(object value)
        {
            return value == null || value == DBNull.Value
                ? "—"
                : "₹" + Convert.ToDecimal(value, CultureInfo.InvariantCulture).ToString("N2", CultureInfo.CurrentCulture);
        }

        private static string FormatCoordinate(object value)
        {
            return value == null || value == DBNull.Value
                ? "—"
                : Convert.ToDecimal(value, CultureInfo.InvariantCulture)
                    .ToString("0.######", CultureInfo.InvariantCulture);
        }

        private static string FormatArea(object value)
        {
            if (value == null || value == DBNull.Value) return "—";
            decimal squareMeters = Convert.ToDecimal(value, CultureInfo.InvariantCulture);
            return squareMeters >= 10000m
                ? (squareMeters / 10000m).ToString("N2", CultureInfo.CurrentCulture) + " hectares"
                : squareMeters.ToString("N2", CultureInfo.CurrentCulture) + " m²";
        }

        private static string FormatIndiaDate(object value)
        {
            return value == null || value == DBNull.Value
                ? "—"
                : HttpUtility.HtmlEncode(TenderLifecycleFiles.FormatIndiaDateTime(value)) + " IST";
        }

        private void BindGrid(SqlConnection connection, GridView grid, string sql)
        {
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                DataTable table = new DataTable();
                using (SqlDataAdapter adapter = new SqlDataAdapter(command)) adapter.Fill(table);
                grid.DataSource = table;
                grid.DataBind();
            }
        }

        protected void AddBoqButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess()) return;
            if (!CanManageTenderPreparation())
            {
                ShowError("BOQ items can only be changed by an authorized department user while the tender is editable.");
                return;
            }
            decimal quantity, rate;
            if (String.IsNullOrWhiteSpace(ItemName.Text) || ItemName.Text.Trim().Length > 200 ||
                ItemDescription.Text.Length > 500 || String.IsNullOrWhiteSpace(Unit.Text) || Unit.Text.Trim().Length > 20 ||
                !Decimal.TryParse(Quantity.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out quantity) || quantity <= 0 ||
                !Decimal.TryParse(Rate.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out rate) || rate <= 0)
            {
                ShowError("Enter an item name (maximum 200 characters), unit (maximum 20 characters), positive quantity and rate, and valid description.");
                return;
            }
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                using (SqlCommand command = new SqlCommand(
                    @"INSERT INTO dbo.BOQ (TenderId,ItemName,Description,Quantity,Unit,Rate)
                      VALUES (@TenderId,@ItemName,@Description,@Quantity,@Unit,@Rate);
                      SELECT CAST(SCOPE_IDENTITY() AS int);", connection, transaction))
                {
                    ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                    AddText(command, "@ItemName", SqlDbType.NVarChar, ItemName.Text, 200);
                    AddText(command, "@Description", SqlDbType.NVarChar, ItemDescription.Text, 500);
                    ModuleDb.AddParameter(command, "@Quantity", SqlDbType.Decimal, quantity);
                    AddText(command, "@Unit", SqlDbType.NVarChar, Unit.Text, 20);
                    ModuleDb.AddParameter(command, "@Rate", SqlDbType.Decimal, rate);
                    int boqId = Convert.ToInt32(command.ExecuteScalar());
                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, "Create", "BOQItem", boqId, ItemName.Text.Trim(), Request.UserHostAddress);
                    transaction.Commit();
                }
                Message.Text = "<div class=\"message success\">BOQ item added.</div>";
                LoadTender();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "BOQ item insert failed.", ex);
                ShowError("The BOQ item could not be saved.");
            }
        }

        protected void BoqGrid_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "RemoveItem") return;
            if (!RequireTenderAccess()) return;
            int boqId;
            if (!Int32.TryParse(Convert.ToString(e.CommandArgument), out boqId) || boqId <= 0 ||
                !CanManageTenderPreparation())
            {
                ShowError("This BOQ item cannot be removed.");
                return;
            }
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    using (SqlCommand command = new SqlCommand("DELETE FROM dbo.BOQ WHERE BOQId=@BOQId AND TenderId=@TenderId;", connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@BOQId", SqlDbType.Int, boqId);
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        if (command.ExecuteNonQuery() != 1) throw new InvalidOperationException("The requested BOQ item was not found.");
                    }
                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, "Delete", "BOQItem", boqId, null, Request.UserHostAddress);
                    transaction.Commit();
                }
                LoadTender();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "BOQ item delete failed.", ex);
                ShowError("The BOQ item could not be removed.");
            }
        }

        protected void UploadButton_Click(object sender, EventArgs e)
        {
            int editingDocumentId;
            bool isEditing = Int32.TryParse(EditingDocumentId.Value, out editingDocumentId) &&
                editingDocumentId > 0;
            if (!RequireTenderAccess() || !CanUploadTenderDocuments())
            {
                ShowError("Only Tender Cell can add or manage documents during its assigned document stage.");
                return;
            }
            Page.Validate("TenderDocument");
            if (!Page.IsValid) return;

            string documentTitle = (DocumentNameText.Text ?? String.Empty).Trim();
            string documentDescription = (DocumentDescriptionText.Text ?? String.Empty).Trim();
            string documentRemarks = (DocumentRemarksText.Text ?? String.Empty).Trim();
            if (documentTitle.Length == 0 || documentTitle.Length > 250 ||
                documentDescription.Length > 2000 || documentRemarks.Length > 1000)
            {
                ShowError("Enter a document title and keep the description and remarks within their limits.");
                return;
            }

            bool isReplacement = String.Equals(ReplacingDocumentFile.Value, "true", StringComparison.OrdinalIgnoreCase);
            List<HttpPostedFile> postedFiles = GetPostedTenderDocumentFiles();
            if (!isEditing)
            {
                if (postedFiles.Count == 0)
                {
                    ShowError("Select at least one file to add a document.");
                    return;
                }
                try
                {
                    List<string> savedPaths = new List<string>();
                    AddTenderDocuments(postedFiles, documentTitle, documentDescription,
                        documentRemarks, savedPaths);
                    DocumentFormPanel.Visible = false;
                    ResetDocumentForm();
                    LoadTender();
                    Message.Text = "<div class=\"message success\">" +
                        postedFiles.Count.ToString(CultureInfo.InvariantCulture) +
                        " tender document(s) added.</div>";
                }
                catch (SqlException ex)
                {
                    Trace.Warn("DepartmentModule", "Tender documents could not be added.", ex);
                    ShowError("The tender documents could not be saved. Please retry.");
                }
                catch (IOException ex)
                {
                    Trace.Warn("DepartmentModule", "Tender document files could not be saved.", ex);
                    ShowError("The tender document files could not be saved. Please retry.");
                }
                catch (UnauthorizedAccessException ex)
                {
                    Trace.Warn("DepartmentModule", "Tender document storage access was denied.", ex);
                    ShowError("The file storage location is not available to the application. Contact support.");
                }
                catch (InvalidOperationException ex)
                {
                    ShowError(ex.Message);
                }
                return;
            }

            if (postedFiles.Count > 1 || (isReplacement && postedFiles.Count != 1) ||
                (!isReplacement && postedFiles.Count != 0))
            {
                ShowError(isReplacement
                    ? "Select exactly one file to replace the current document version."
                    : "Use Replace document to upload a new version.");
                return;
            }
            bool hasFile = postedFiles.Count == 1;
            HttpPostedFile postedFile = hasFile ? postedFiles[0] : null;

            string originalName = null;
            string extension = null;
            long fileSize = 0;
            if (hasFile)
            {
                originalName = SafeTenderDocumentFileName(postedFile.FileName);
                extension = Path.GetExtension(originalName).ToLowerInvariant();
                string[] allowed = { ".pdf", ".doc", ".docx", ".xls", ".xlsx", ".jpg", ".jpeg", ".png" };
                fileSize = postedFile.ContentLength;
                if (originalName.Length == 0 || originalName.Length > 260 || fileSize <= 0 ||
                    fileSize > 10 * 1024 * 1024 || Array.IndexOf(allowed, extension) < 0 ||
                    !IsAllowedTenderDocumentMimeType(postedFile.ContentType, extension) ||
                    !TenderLifecycleFiles.HasAllowedContentSignature(postedFile.InputStream, extension))
                {
                    ShowError("Choose a valid PDF, Office document, JPEG, or PNG no larger than 10 MB.");
                    return;
                }
            }

            string savedFullPath = null;
            string savedRelativePath = null;
            bool committed = false;
            try
            {
                if (hasFile)
                {
                    string storedName = Guid.NewGuid().ToString("N") + extension;
                    string uploadRoot = System.Configuration.ConfigurationManager.AppSettings["UploadRoot"] ?? "~/Uploads";
                    string folder = Server.MapPath(uploadRoot.TrimEnd('/', '\\') + "/tenders/" +
                        TenderId.ToString(CultureInfo.InvariantCulture));
                    Directory.CreateDirectory(folder);
                    savedFullPath = Path.Combine(folder, storedName);
                    savedRelativePath = "Uploads/tenders/" +
                        TenderId.ToString(CultureInfo.InvariantCulture) + "/" + storedName;
                    postedFile.SaveAs(savedFullPath);
                }

                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    int documentId = editingDocumentId;
                    string auditAction = hasFile ? "ReplaceFile" : "Update";
                    string auditDetails = String.Format(CultureInfo.InvariantCulture,
                        "TenderId={0}; name={1}; file={2}",
                        TenderId, documentTitle, hasFile ? originalName : String.Empty);
                    if (isEditing)
                    {
                        using (SqlCommand command = new SqlCommand(
                            @"SELECT COUNT(1) FROM dbo.TenderDocuments WITH (UPDLOCK,HOLDLOCK)
                              WHERE DocumentId=@DocumentId AND TenderId=@TenderId AND IsDeleted=0;", connection, transaction))
                        {
                            ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, editingDocumentId);
                            ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                            if (Convert.ToInt32(command.ExecuteScalar(), CultureInfo.InvariantCulture) != 1)
                                throw new InvalidOperationException("The selected document no longer exists on this tender.");
                        }

                        if (hasFile)
                        {
                            using (SqlCommand command = new SqlCommand(
                                @"INSERT INTO dbo.TenderDocumentFileHistory
                                    (TenderId,DocumentId,DocumentType,DocumentName,DocumentDescription,
                                     FileName,FilePath,FileExtension,FileSizeBytes,MimeType,
                                     UploadedBy,UploadedDate,DocumentRevision,ActionName,ActionBy)
                                  SELECT TenderId,DocumentId,DocumentType,DocumentName,DocumentDescription,
                                         FileName,FilePath,FileExtension,FileSizeBytes,MimeType,
                                         UploadedBy,UploadedDate,DocumentRevision,N'Replaced',@UserId
                                  FROM dbo.TenderDocuments
                                  WHERE DocumentId=@DocumentId AND TenderId=@TenderId AND IsDeleted=0;",
                                connection, transaction))
                            {
                                ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                                ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, editingDocumentId);
                                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                                if (command.ExecuteNonQuery() != 1)
                                    throw new InvalidOperationException("The previous document version could not be preserved.");
                            }
                        }

                        using (SqlCommand command = new SqlCommand(
                            @"UPDATE dbo.TenderDocuments
                              SET DocumentName=@DocumentName,DocumentDescription=@DocumentDescription,Remarks=@Remarks,
                                  FileName=CASE WHEN @HasFile=1 THEN @FileName ELSE FileName END,
                                  FilePath=CASE WHEN @HasFile=1 THEN @FilePath ELSE FilePath END,
                                  FileExtension=CASE WHEN @HasFile=1 THEN @FileExtension ELSE FileExtension END,
                                  MimeType=CASE WHEN @HasFile=1 THEN @MimeType ELSE MimeType END,
                                  FileSizeBytes=CASE WHEN @HasFile=1 THEN @FileSizeBytes ELSE FileSizeBytes END,
                                  UploadedBy=CASE WHEN @HasFile=1 THEN @UploadedBy ELSE UploadedBy END,
                                  UploadedDate=CASE WHEN @HasFile=1 THEN SYSUTCDATETIME() ELSE UploadedDate END,
                                  VerificationStatus=CASE WHEN @HasFile=1 THEN NULL ELSE VerificationStatus END,
                                  VerificationRemarks=CASE WHEN @HasFile=1 THEN NULL ELSE VerificationRemarks END,
                                  VerifiedBy=CASE WHEN @HasFile=1 THEN NULL ELSE VerifiedBy END,
                                  VerifiedAtUtc=CASE WHEN @HasFile=1 THEN NULL ELSE VerifiedAtUtc END,
                                  DocumentRevision=CASE WHEN @HasFile=1 THEN DocumentRevision+1 ELSE DocumentRevision END
                              WHERE DocumentId=@DocumentId AND TenderId=@TenderId AND IsDeleted=0;", connection, transaction))
                        {
                            ModuleDb.AddParameter(command, "@DocumentName", SqlDbType.NVarChar,
                                documentTitle, 250);
                            ModuleDb.AddParameter(command, "@DocumentDescription", SqlDbType.NVarChar,
                                String.IsNullOrWhiteSpace(documentDescription)
                                    ? (object)null : documentDescription, 2000);
                            ModuleDb.AddParameter(command, "@Remarks", SqlDbType.NVarChar,
                                String.IsNullOrWhiteSpace(documentRemarks) ? (object)null : documentRemarks, 1000);
                            ModuleDb.AddParameter(command, "@FileName", SqlDbType.NVarChar,
                                originalName, 260);
                            ModuleDb.AddParameter(command, "@FilePath", SqlDbType.NVarChar,
                                savedRelativePath, 400);
                            ModuleDb.AddParameter(command, "@FileExtension", SqlDbType.NVarChar,
                                extension, 10);
                            ModuleDb.AddParameter(command, "@FileSizeBytes", SqlDbType.BigInt,
                                hasFile ? (object)fileSize : null);
                            ModuleDb.AddParameter(command, "@MimeType", SqlDbType.NVarChar,
                                GetTenderDocumentMimeType(extension), 100);
                            ModuleDb.AddParameter(command, "@HasFile", SqlDbType.Bit, hasFile);
                            ModuleDb.AddParameter(command, "@UploadedBy", SqlDbType.Int, CurrentUserId);
                            ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, editingDocumentId);
                            ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                            if (command.ExecuteNonQuery() != 1)
                                throw new InvalidOperationException("The selected document could not be updated.");
                        }
                        documentId = editingDocumentId;
                        auditAction = hasFile ? "ReplaceFile" : "Update";
                        auditDetails = String.Format(CultureInfo.InvariantCulture,
                            "TenderId={0}; name={1}; file={2}",
                            TenderId, documentTitle,
                            hasFile ? originalName : String.Empty);
                    }

                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, auditAction,
                        "TenderDocument", documentId, auditDetails, Request.UserHostAddress);
                    transaction.Commit();
                    committed = true;
                }

                ResetDocumentForm();
                DocumentFormPanel.Visible = false;
                LoadTender();
                Message.Text = "<div class=\"message success\">Tender document details saved; prior file versions remain available.</div>";
            }
            catch (SqlException ex)
            {
                if (!committed) CleanupNewDocumentFile(savedFullPath);
                Trace.Warn("DepartmentModule", "Tender document database operation failed.", ex);
                ShowError("The tender document could not be saved. Please retry.");
            }
            catch (IOException ex)
            {
                if (!committed) CleanupNewDocumentFile(savedFullPath);
                Trace.Warn("DepartmentModule", "Tender document file operation failed.", ex);
                ShowError("The tender document file could not be saved. Please retry.");
            }
            catch (UnauthorizedAccessException ex)
            {
                if (!committed) CleanupNewDocumentFile(savedFullPath);
                Trace.Warn("DepartmentModule", "Tender document storage access was denied.", ex);
                ShowError("The file storage location is not available to the application. Contact support.");
            }
            catch (InvalidOperationException ex)
            {
                if (!committed) CleanupNewDocumentFile(savedFullPath);
                ShowError(ex.Message);
            }
        }

        private List<HttpPostedFile> GetPostedTenderDocumentFiles()
        {
            List<HttpPostedFile> files = new List<HttpPostedFile>();
            if (DocumentFile == null || !DocumentFile.HasFile) return files;

            for (int index = 0; index < DocumentFile.PostedFiles.Count; index++)
            {
                HttpPostedFile file = DocumentFile.PostedFiles[index];
                if (file != null && file.ContentLength > 0) files.Add(file);
            }
            return files;
        }

        private void AddTenderDocuments(IList<HttpPostedFile> files, string documentTitle,
            string documentDescription, string documentRemarks, IList<string> savedPaths)
        {
            List<UploadedTenderDocumentFile> preparedFiles = new List<UploadedTenderDocumentFile>();
            string[] allowedExtensions = { ".pdf", ".doc", ".docx", ".xls", ".xlsx", ".jpg", ".jpeg", ".png" };
            string uploadRoot = System.Configuration.ConfigurationManager.AppSettings["UploadRoot"] ?? "~/Uploads";
            string folder = Server.MapPath(uploadRoot.TrimEnd('/', '\\') + "/tenders/" +
                TenderId.ToString(CultureInfo.InvariantCulture));
            Directory.CreateDirectory(folder);

            foreach (HttpPostedFile postedFile in files)
            {
                string originalName = SafeTenderDocumentFileName(postedFile.FileName);
                string extension = Path.GetExtension(originalName).ToLowerInvariant();
                long fileSize = postedFile.ContentLength;
                if (originalName.Length == 0 || originalName.Length > 260 || fileSize <= 0 ||
                    fileSize > 10 * 1024 * 1024 || Array.IndexOf(allowedExtensions, extension) < 0 ||
                    !IsAllowedTenderDocumentMimeType(postedFile.ContentType, extension) ||
                    !TenderLifecycleFiles.HasAllowedContentSignature(postedFile.InputStream, extension))
                    throw new InvalidOperationException("Choose valid PDF, Office, JPEG, or PNG files no larger than 10 MB each.");

                UploadedTenderDocumentFile file = new UploadedTenderDocumentFile();
                file.PostedFile = postedFile;
                file.OriginalName = originalName;
                file.Extension = extension;
                file.SizeBytes = fileSize;
                string storedName = Guid.NewGuid().ToString("N") + extension;
                file.FullPath = Path.Combine(folder, storedName);
                file.RelativePath = "Uploads/tenders/" +
                    TenderId.ToString(CultureInfo.InvariantCulture) + "/" + storedName;
                preparedFiles.Add(file);
            }

            bool committed = false;
            try
            {
                foreach (UploadedTenderDocumentFile file in preparedFiles)
                {
                    savedPaths.Add(file.FullPath);
                    file.PostedFile.SaveAs(file.FullPath);
                }

                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    if (IsDocumentCorrectionStage)
                        EnsureDocumentCorrectionStage(connection, transaction);

                    foreach (UploadedTenderDocumentFile file in preparedFiles)
                    {
                        string title = preparedFiles.Count == 1
                            ? documentTitle
                            : (documentTitle + " - " + file.OriginalName);
                        if (title.Length > 250) title = title.Substring(0, 250);
                        int documentId;
                        using (SqlCommand command = new SqlCommand(
                            @"INSERT INTO dbo.TenderDocuments
                                (TenderId,DocumentTypeId,DocumentType,DocumentName,DocumentDescription,Remarks,
                                 FileName,FilePath,FileExtension,FileSizeBytes,MimeType,UploadedBy,UploadedDate,
                                 DocumentRevision,IsDeleted)
                              VALUES
                                (@TenderId,NULL,N'User-defined',@DocumentName,@DocumentDescription,@Remarks,
                                 @FileName,@FilePath,@FileExtension,@FileSizeBytes,@MimeType,@UploadedBy,
                                 SYSUTCDATETIME(),1,0);
                              SELECT CAST(SCOPE_IDENTITY() AS int);", connection, transaction))
                        {
                            ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                            ModuleDb.AddParameter(command, "@DocumentName", SqlDbType.NVarChar, title, 250);
                            ModuleDb.AddParameter(command, "@DocumentDescription", SqlDbType.NVarChar,
                                String.IsNullOrWhiteSpace(documentDescription)
                                    ? (object)null : documentDescription, 2000);
                            ModuleDb.AddParameter(command, "@Remarks", SqlDbType.NVarChar,
                                String.IsNullOrWhiteSpace(documentRemarks) ? (object)null : documentRemarks, 1000);
                            ModuleDb.AddParameter(command, "@FileName", SqlDbType.NVarChar, file.OriginalName, 260);
                            ModuleDb.AddParameter(command, "@FilePath", SqlDbType.NVarChar, file.RelativePath, 400);
                            ModuleDb.AddParameter(command, "@FileExtension", SqlDbType.NVarChar, file.Extension, 10);
                            ModuleDb.AddParameter(command, "@FileSizeBytes", SqlDbType.BigInt, file.SizeBytes);
                            ModuleDb.AddParameter(command, "@MimeType", SqlDbType.NVarChar,
                                GetTenderDocumentMimeType(file.Extension), 100);
                            ModuleDb.AddParameter(command, "@UploadedBy", SqlDbType.Int, CurrentUserId);
                            documentId = Convert.ToInt32(command.ExecuteScalar(), CultureInfo.InvariantCulture);
                        }

                        ModuleDb.AddAudit(connection, transaction, CurrentUserId, "Upload",
                            "TenderDocument", documentId,
                            String.Format(CultureInfo.InvariantCulture,
                                "TenderId={0}; title={1}; file={2}", TenderId, title, file.OriginalName),
                            Request.UserHostAddress);
                    }
                    transaction.Commit();
                    committed = true;
                }
            }
            finally
            {
                if (!committed)
                    foreach (string savedPath in savedPaths) CleanupNewDocumentFile(savedPath);
            }
        }

        private bool CanManageTenderDocuments()
        {
            return CanUploadTenderDocuments();
        }

        private bool CanUploadTenderDocuments()
        {
            return IsFinalWorkflow && IsAuthorizedTender && IsTenderCellUploadStage &&
                TenderFinalizedWorkflowService.IsTenderCell(CurrentRoleCode) &&
                HasPermission("tender.cell.verify");
        }

        protected bool CanEditTenderDocuments
        {
            get { return CanUploadTenderDocuments(); }
        }

        private void EnsureDocumentCorrectionStage(SqlConnection connection, SqlTransaction transaction)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT COUNT(1)
                  FROM dbo.Tender t WITH (UPDLOCK,HOLDLOCK)
                  INNER JOIN dbo.TenderWorkflowAssignments a WITH (UPDLOCK,HOLDLOCK)
                    ON a.TenderId=t.TenderId AND a.IsCurrent=1 AND a.DepartmentId=t.DepartmentId
                  INNER JOIN dbo.WorkflowStages s ON s.StageId=a.StageId
                  INNER JOIN dbo.TenderDocumentShortfalls sf WITH (UPDLOCK,HOLDLOCK)
                    ON sf.TenderDocumentShortfallId=a.ShortfallId AND sf.TenderId=t.TenderId
                  WHERE t.TenderId=@TenderId AND t.WorkflowVersion=2 AND t.IsDeleted=0
                    AND t.CurrentStatus=N'Pending JE Document Correction'
                    AND a.AssignedRoleId=@RoleId
                    AND (a.AssignedUserId IS NULL OR a.AssignedUserId=@UserId)
                    AND (a.AssignedUserId=@UserId OR
                         (@DepartmentId IS NOT NULL AND a.DepartmentId=@DepartmentId))
                    AND s.StageName=N'Final_JE_CorrectTenderDocuments'
                    AND sf.ResolutionStatus=N'Open'
                    AND sf.DeadlineAtUtc>=SYSUTCDATETIME();", connection, transaction))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                ModuleDb.AddParameter(command, "@RoleId", SqlDbType.Int, CurrentRoleId);
                ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                ModuleDb.AddParameter(command, "@DepartmentId", SqlDbType.Int,
                    CurrentDepartmentId.HasValue ? (object)CurrentDepartmentId.Value : null);
                if (Convert.ToInt32(command.ExecuteScalar(), CultureInfo.InvariantCulture) != 1)
                    throw new InvalidOperationException("The tender correction stage is no longer active or its 3-day deadline has passed.");
            }
        }

        private void DeleteTenderDocument(int documentId)
        {
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    using (SqlCommand command = new SqlCommand(
                        @"INSERT INTO dbo.TenderDocumentFileHistory
                            (TenderId,DocumentId,DocumentType,DocumentName,DocumentDescription,
                             FileName,FilePath,FileExtension,FileSizeBytes,MimeType,
                             UploadedBy,UploadedDate,DocumentRevision,ActionName,ActionBy)
                          SELECT TenderId,DocumentId,DocumentType,DocumentName,DocumentDescription,
                                 FileName,FilePath,FileExtension,FileSizeBytes,MimeType,
                                 UploadedBy,UploadedDate,DocumentRevision,N'Deleted',@UserId
                          FROM dbo.TenderDocuments WITH (UPDLOCK,HOLDLOCK)
                          WHERE DocumentId=@DocumentId AND TenderId=@TenderId AND IsDeleted=0;",
                        connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                        ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, documentId);
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        if (command.ExecuteNonQuery() != 1)
                            throw new InvalidOperationException("The selected document no longer exists on this tender.");
                    }

                    using (SqlCommand command = new SqlCommand(
                        @"UPDATE dbo.TenderDocuments
                          SET IsDeleted=1,DeletedAtUtc=SYSUTCDATETIME(),DeletedBy=@UserId
                          WHERE DocumentId=@DocumentId AND TenderId=@TenderId AND IsDeleted=0;",
                        connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@DocumentId", SqlDbType.Int, documentId);
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                        if (command.ExecuteNonQuery() != 1)
                            throw new InvalidOperationException("The selected document could not be deleted.");
                    }

                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, "Delete",
                        "TenderDocument", documentId,
                        String.Format(CultureInfo.InvariantCulture, "TenderId={0}", TenderId),
                        Request.UserHostAddress);
                    transaction.Commit();
                }

                DocumentsGrid.PageIndex = 0;
                LoadTender();
                Message.Text = "<div class=\"message success\">Tender document removed from the current list; its file version remains in history.</div>";
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "Tender document deletion failed.", ex);
                ShowError("The tender document could not be deleted. Please retry.");
            }
            catch (InvalidOperationException ex)
            {
                ShowError(ex.Message);
            }
        }

        private static string GetTenderDocumentMimeType(string extension)
        {
            switch ((extension ?? String.Empty).ToLowerInvariant())
            {
                case ".pdf": return "application/pdf";
                case ".doc": return "application/msword";
                case ".docx": return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
                case ".xls": return "application/vnd.ms-excel";
                case ".xlsx": return "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                case ".jpg":
                case ".jpeg": return "image/jpeg";
                case ".png": return "image/png";
                default: return "application/octet-stream";
            }
        }

        private static bool IsAllowedTenderDocumentMimeType(string contentType, string extension)
        {
            if (String.IsNullOrWhiteSpace(contentType) ||
                String.Equals(contentType, "application/octet-stream", StringComparison.OrdinalIgnoreCase))
                return true;

            string normalizedType = contentType.Split(';')[0].Trim();
            string expectedType = GetTenderDocumentMimeType(extension);
            return String.Equals(normalizedType, expectedType, StringComparison.OrdinalIgnoreCase) ||
                ((extension == ".docx" || extension == ".xlsx") &&
                 String.Equals(normalizedType, "application/zip", StringComparison.OrdinalIgnoreCase)) ||
                ((extension == ".jpg" || extension == ".jpeg") &&
                 String.Equals(normalizedType, "image/pjpeg", StringComparison.OrdinalIgnoreCase));
        }

        private static string SafeTenderDocumentFileName(string fileName)
        {
            string normalized = (fileName ?? String.Empty).Replace('\\', '/');
            string safeName = Path.GetFileName(normalized);
            char[] invalidCharacters = Path.GetInvalidFileNameChars();
            StringBuilder result = new StringBuilder(safeName.Length);
            foreach (char character in safeName)
                if (!Char.IsControl(character) && Array.IndexOf(invalidCharacters, character) < 0)
                    result.Append(character);
            return result.ToString().Trim();
        }

        private void CleanupNewDocumentFile(string fullPath)
        {
            if (String.IsNullOrWhiteSpace(fullPath) || !File.Exists(fullPath)) return;
            try
            {
                File.Delete(fullPath);
            }
            catch (IOException ex)
            {
                Trace.Warn("DepartmentModule", "An uncommitted tender document file could not be cleaned up.", ex);
            }
            catch (UnauthorizedAccessException ex)
            {
                Trace.Warn("DepartmentModule", "Cleanup of an uncommitted tender document file was denied.", ex);
            }
        }

        protected void SubmitWorkflowButton_Click(object sender, EventArgs e) { SaveTransition("Submitted"); }
        protected void ApproveButton_Click(object sender, EventArgs e) { SaveTransition("Approved"); }
        protected void RejectButton_Click(object sender, EventArgs e) { SaveTransition("Rejected"); }

        protected void DeleteTenderButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess()) return;
            if (!IsJeAdministrator ||
                !IsEditableDraft || !String.Equals(TenderStatus, "Draft", StringComparison.OrdinalIgnoreCase))
            {
                ShowError("Only an administrator can delete a draft at its initial workflow stage.");
                return;
            }

            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    using (SqlCommand command = new SqlCommand(
                        @"UPDATE t
                          SET IsDeleted=1,ModifiedBy=@ModifiedBy,ModifiedDate=SYSUTCDATETIME()
                          FROM dbo.Tender t
                          WHERE t.TenderId=@TenderId AND t.CurrentStatus=N'Draft' AND t.IsDeleted=0
                            AND (t.WorkflowVersion=1 OR
                                 (t.WorkflowVersion=2 AND EXISTS
                                     (SELECT 1 FROM dbo.TenderWorkflowAssignments a
                                      INNER JOIN dbo.WorkflowStages s ON s.StageId=a.StageId
                                      WHERE a.TenderId=t.TenderId AND a.IsCurrent=1
                                        AND s.StageName=N'Final_JE_SubmitTender')));", connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@ModifiedBy", SqlDbType.Int, CurrentUserId);
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        if (command.ExecuteNonQuery() != 1)
                            throw new InvalidOperationException("Only an initial-stage draft tender can be deleted.");
                    }

                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, "Delete", "Tender",
                        TenderId, "Soft deleted draft tender", Request.UserHostAddress);
                    transaction.Commit();
                }

                Response.Redirect("~/Pages/Tenders.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "Tender deletion failed.", ex);
                ShowError("The tender could not be deleted. Please retry or contact support.");
            }
            catch (InvalidOperationException ex)
            {
                ShowError(ex.Message);
            }
        }

        private void SaveTransition(string action)
        {
            if (!RequireTenderAccess()) return;
            if (String.Equals(TenderStatus, "Tender Published", StringComparison.OrdinalIgnoreCase))
            {
                ShowError("Bid opening is managed by the authorized opening workflow after the approved publication closing time.");
                return;
            }
            if (IsFinalWorkflow)
            {
                ShowError("This tender uses the assigned workflow. Use the assigned workflow queue to submit or approve it.");
                return;
            }
            WorkflowTransition transition = WorkflowRules.ForStatus(TenderStatus);
            if (transition == null)
            {
                ShowError("No workflow action is available for the current status.");
                return;
            }

            bool isSubmit = action == "Submitted";
            bool isBudgetOpinion = String.Equals(TenderStatus, "Budget Approval Pending", StringComparison.OrdinalIgnoreCase) &&
                IsJeAdministrator;
            decimal? approvedBudgetAmount = null;
            if (isBudgetOpinion && action == "Approved")
            {
                decimal amount;
                if (!Decimal.TryParse(ApprovedBudgetAmount.Text, NumberStyles.AllowDecimalPoint,
                        CultureInfo.InvariantCulture, out amount) || amount <= 0 ||
                    Decimal.Round(amount, 2) != amount || amount > 9999999999999999.99m)
                {
                    ShowError("Enter a positive approved budget amount with no more than two decimal places.");
                    return;
                }
                approvedBudgetAmount = amount;
            }
            if (isBudgetOpinion && action == "Rejected" && String.IsNullOrWhiteSpace(Remarks.Text))
            {
                ShowError("Enter the reason and remarks for a negative budget opinion.");
                return;
            }
            string[] allowedRoles = isSubmit ? transition.SubmitRoles : transition.ApproverRoles;
            if (allowedRoles.Length == 0 || !WorkflowRolesAllowed(allowedRoles))
            {
                ShowError("Your role is not authorized to perform this workflow action.");
                return;
            }
            if (Remarks.Text.Length > 1000)
            {
                ShowError("Remarks must be no longer than 1,000 characters.");
                return;
            }
            string nextStatus = action == "Rejected"
                ? (isBudgetOpinion ? "Budget Revision Required" : transition.RejectStatus)
                : transition.NextStatus;
            try
            {
                using (SqlConnection connection = ModuleDb.OpenConnection())
                using (SqlTransaction transaction = connection.BeginTransaction())
                {
                    string previousStatus;
                    using (SqlCommand command = new SqlCommand("SELECT CurrentStatus,WorkflowVersion FROM dbo.Tender WITH (UPDLOCK, ROWLOCK) WHERE TenderId=@TenderId AND IsDeleted=0;", connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        using (SqlDataReader reader = command.ExecuteReader())
                        {
                            if (!reader.Read()) throw new InvalidOperationException("Tender no longer exists.");
                            previousStatus = Convert.ToString(reader["CurrentStatus"]);
                            if (Convert.ToInt16(reader["WorkflowVersion"], CultureInfo.InvariantCulture) != 1)
                                throw new InvalidOperationException("This tender uses the assigned workflow. Use the assigned workflow queue.");
                        }
                    }
                    if (!String.Equals(previousStatus, TenderStatus, StringComparison.Ordinal))
                        throw new InvalidOperationException("Tender status changed. Refresh the page before acting.");

                    if (isSubmit && String.Equals(TenderStatus, "Tender Draft Created", StringComparison.OrdinalIgnoreCase))
                        EnsureTenderPreparationComplete(connection, transaction);

                    using (SqlCommand command = new SqlCommand(
                        @"UPDATE dbo.Tender SET CurrentStatus=@NewStatus,ModifiedBy=@UserId,ModifiedDate=SYSUTCDATETIME()
                          WHERE TenderId=@TenderId AND CurrentStatus=@PreviousStatus AND WorkflowVersion=1 AND IsDeleted=0;", connection, transaction))
                    {
                        AddText(command, "@NewStatus", SqlDbType.NVarChar, nextStatus, 50);
                        ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        AddText(command, "@PreviousStatus", SqlDbType.NVarChar, previousStatus, 50);
                        if (command.ExecuteNonQuery() != 1) throw new InvalidOperationException("Tender status changed. Refresh the page before acting.");
                    }

                    using (SqlCommand command = new SqlCommand(
                        @"INSERT INTO dbo.ApprovalHistory (TenderId,ApprovalStage,PreviousStatus,NewStatus,Status,ApprovedBy,RoleAtAction,Remarks)
                          VALUES (@TenderId,@Stage,@PreviousStatus,@NewStatus,@Action,@UserId,@Role,@Remarks);", connection, transaction))
                    {
                        ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                        AddText(command, "@Stage", SqlDbType.NVarChar, transition.Stage, 80);
                        AddText(command, "@PreviousStatus", SqlDbType.NVarChar, previousStatus, 50);
                        AddText(command, "@NewStatus", SqlDbType.NVarChar, nextStatus, 50);
                        AddText(command, "@Action", SqlDbType.NVarChar, action, 20);
                        ModuleDb.AddParameter(command, "@UserId", SqlDbType.Int, CurrentUserId);
                        AddText(command, "@Role", SqlDbType.NVarChar, CurrentRole, 50);
                        AddText(command, "@Remarks", SqlDbType.NVarChar, Remarks.Text, 1000);
                        command.ExecuteNonQuery();
                    }
                    if (isBudgetOpinion)
                    {
                        using (SqlCommand opinion = new SqlCommand(
                            @"INSERT INTO dbo.TenderBudgetOpinions
                                (TenderId,Opinion,ApprovedAmount,Remarks,ApprovedBy)
                              VALUES(@TenderId,@Opinion,@ApprovedAmount,@Remarks,@UserId);", connection, transaction))
                        {
                            ModuleDb.AddParameter(opinion, "@TenderId", SqlDbType.Int, TenderId);
                            AddText(opinion, "@Opinion", SqlDbType.NVarChar,
                                action == "Approved" ? "Positive" : "Negative", 10);
                            ModuleDb.AddParameter(opinion, "@ApprovedAmount", SqlDbType.Decimal, approvedBudgetAmount);
                            AddText(opinion, "@Remarks", SqlDbType.NVarChar, Remarks.Text, 1000);
                            ModuleDb.AddParameter(opinion, "@UserId", SqlDbType.Int, CurrentUserId);
                            opinion.ExecuteNonQuery();
                        }
                    }
                    using (SqlCommand lifecycle = new SqlCommand(
                        @"INSERT INTO dbo.TenderLifecycleHistory
                            (TenderId,PreviousStatus,NewStatus,ActionName,ActionBy,RoleAtAction,DepartmentId,Remarks)
                          VALUES(@TenderId,@PreviousStatus,@NewStatus,@StageAction,@UserId,@Role,@DepartmentId,@Remarks);",
                        connection, transaction))
                    {
                        ModuleDb.AddParameter(lifecycle, "@TenderId", SqlDbType.Int, TenderId);
                        AddText(lifecycle, "@PreviousStatus", SqlDbType.NVarChar, previousStatus, 50);
                        AddText(lifecycle, "@NewStatus", SqlDbType.NVarChar, nextStatus, 50);
                        AddText(lifecycle, "@StageAction", SqlDbType.NVarChar, transition.Stage, 80);
                        ModuleDb.AddParameter(lifecycle, "@UserId", SqlDbType.Int, CurrentUserId);
                        AddText(lifecycle, "@Role", SqlDbType.NVarChar, CurrentRole, 50);
                        ModuleDb.AddParameter(lifecycle, "@DepartmentId", SqlDbType.Int,
                            CurrentDepartmentId.HasValue ? (object)CurrentDepartmentId.Value : null);
                        AddText(lifecycle, "@Remarks", SqlDbType.NVarChar, Remarks.Text, 1000);
                        lifecycle.ExecuteNonQuery();
                    }
                    ModuleDb.AddAudit(connection, transaction, CurrentUserId, action, "Tender", TenderId, nextStatus, Request.UserHostAddress);
                    transaction.Commit();
                }
                Message.Text = "<div class=\"message success\">Tender status changed to " + HttpUtility.HtmlEncode(nextStatus) + ".</div>";
                LoadTender();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "Tender workflow transition failed.", ex);
                ShowError("The workflow action could not be saved. Please refresh and retry.");
            }
            catch (InvalidOperationException ex)
            {
                ShowError(ex.Message);
            }
        }

        private void EnsureTenderPreparationComplete(SqlConnection connection, SqlTransaction transaction)
        {
            using (SqlCommand command = new SqlCommand(
                @"SELECT
                    (SELECT COUNT(*) FROM dbo.BOQ WHERE TenderId=@TenderId) AS BOQCount,
                    COUNT(CASE WHEN DocumentType=N'Tender Proposal' THEN 1 END) AS ProposalCount,
                    COUNT(CASE WHEN DocumentType=N'Tender Document' THEN 1 END) AS TenderDocumentCount,
                    COUNT(CASE WHEN DocumentType=N'Technical Supporting Document' THEN 1 END) AS TechnicalDocumentCount,
                    COUNT(CASE WHEN DocumentType=N'Financial Supporting Document' THEN 1 END) AS FinancialDocumentCount
                  FROM dbo.TenderDocuments
                  WHERE TenderId=@TenderId AND IsDeleted=0;", connection, transaction))
            {
                ModuleDb.AddParameter(command, "@TenderId", SqlDbType.Int, TenderId);
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read()) throw new InvalidOperationException("Tender preparation could not be verified.");

                    List<string> missing = new List<string>();
                    if (Convert.ToInt32(reader["BOQCount"], CultureInfo.InvariantCulture) == 0)
                        missing.Add("at least one BOQ item");
                    if (Convert.ToInt32(reader["ProposalCount"], CultureInfo.InvariantCulture) == 0)
                        missing.Add("a Tender Proposal document");
                    if (Convert.ToInt32(reader["TenderDocumentCount"], CultureInfo.InvariantCulture) == 0)
                        missing.Add("a Tender Document");
                    if (Convert.ToInt32(reader["TechnicalDocumentCount"], CultureInfo.InvariantCulture) == 0)
                        missing.Add("a Technical Supporting Document");
                    if (Convert.ToInt32(reader["FinancialDocumentCount"], CultureInfo.InvariantCulture) == 0)
                        missing.Add("a Financial Supporting Document");

                    if (missing.Count > 0)
                        throw new InvalidOperationException(
                            "Before forwarding to Tender Committee, provide " + String.Join(", ", missing) + ".");
                }
            }
        }

        private bool RequireTenderAccess()
        {
            if (IsAuthorizedTender) return true;
            Response.StatusCode = 403;
            Response.TrySkipIisCustomErrors = true;
            ShowError("You are not authorized to access this tender.");
            return false;
        }

        private bool CanManageTenderPreparation()
        {
            if (IsFinalWorkflow)
            {
                if (!IsDraft) return false;
                if (HasPermission("tenders.manage.all")) return true;
                return HasPermission("tender.create.department") && IsEditableDraft;
            }

            return (IsJeAdministrator || HasAnyRole("DepartmentOfficer")) &&
                (IsDraft || String.Equals(TenderStatus, "Budget Revision Required", StringComparison.OrdinalIgnoreCase));
        }

        protected void ForwardTenderToCellButton_Click(object sender, EventArgs e)
        {
            if (!RequireTenderAccess()) return;
            if (!IsJeAdministrator || !IsFinalWorkflow || !IsEditableDraft ||
                !HasPermission("tender.create.department"))
            {
                ShowError("Only the assigned JE can forward a tender from its initial workflow stage.");
                return;
            }

            try
            {
                TenderFinalizedWorkflowService.Transition(TenderId, CurrentUserId, CurrentRoleId,
                    CurrentRoleCode, CurrentDepartmentId, "Final_JE_SubmitTender",
                    "Pending Tender Cell Verification", String.Empty, null,
                    "tender.create.department", Request.UserHostAddress,
                    (connection, transaction, departmentId, previousStatus, newStatus) =>
                        TenderFinalizedWorkflowService.EnsureInitialJeSubmissionReady(
                            this, connection, transaction, TenderId));

                Response.Redirect("~/Pages/TenderDetails.aspx?id=" +
                    TenderId.ToString(CultureInfo.InvariantCulture) + "&workflowForwarded=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DepartmentModule", "JE could not forward the tender to Tender Cell.", ex);
                ShowError("The tender could not be forwarded. Please retry or contact support.");
            }
            catch (InvalidOperationException ex)
            {
                ShowError(ex.Message);
            }
        }

        private void ShowError(string text)
        {
            Message.Text = "<div class=\"message\">" + HttpUtility.HtmlEncode(text) + "</div>";
        }

        private static bool IsBidStageOrLater(string status)
        {
            string[] bidStatuses =
            {
                "Tender Published", "Technical Bid Opening", "Technical Evaluation",
                "Technical Evaluation Approved", "Financial Bid Opening", "Financial Rate Opinion",
                "Financial Evaluation", "MCA Opinion", "Tender Committee Recommendation",
                "Final Approval", "Agreement Completed", "Work Order Generated", "Work Started",
                "Measurement Book Updated", "Bill Submitted", "Bill Approved", "Payment Completed"
            };
            return Array.IndexOf(bidStatuses, status) >= 0;
        }
    }
}
