<%@ Page Title="New Tender" Language="C#" MasterPageFile="~/Pages/Site.Master" AutoEventWireup="true" CodeBehind="TenderForm.aspx.cs" Inherits="DepartmentModule.Pages.TenderForm" %>
<asp:Content ID="Title" ContentPlaceHolderID="TitleContent" runat="server"><asp:Literal ID="FormTitle" runat="server" /></asp:Content>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-heading">
        <div><h1><asp:Literal ID="FormHeading" runat="server" /></h1><div class="muted"><asp:Literal ID="FormDescription" runat="server" /></div></div>
        <a href="Tenders.aspx" class="button secondary">Back to tenders</a>
    </div>
    <asp:Literal ID="Message" runat="server" />
    <section class="card tender-form">
        <asp:ValidationSummary ID="ValidationSummary" runat="server" CssClass="message" HeaderText="Please correct the following:" />
        <div class="tender-wizard-progress-scroll">
            <ol id="TenderWizardProgress" class="tender-wizard-progress" aria-label="Tender creation progress">
                <li data-wizard-nav="1"><button type="button" aria-current="step"><span>1</span><strong>Basic Information</strong><small>Not started</small></button></li>
                <li data-wizard-nav="2"><button type="button"><span>2</span><strong>Technical Verification & Approvals</strong><small>Not started</small></button></li>
                <li data-wizard-nav="3"><button type="button"><span>3</span><strong>GIS Location</strong><small>Not started</small></button></li>
                <li data-wizard-nav="4"><button type="button"><span>4</span><strong>Review & Submit</strong><small>Not started</small></button></li>
            </ol>
        </div>
        <asp:HiddenField ID="WizardCurrentStep" runat="server" Value="1" />
        <asp:HiddenField ID="WizardCompletedStepsMask" runat="server" Value="0" />
        <asp:HiddenField ID="RemoveGisImageFlag" runat="server" Value="false" />
        <asp:HiddenField ID="JeAdministratorFlag" runat="server" />
        <asp:HiddenField ID="DocumentVerificationOnlyFlag" runat="server" />
        <asp:HiddenField ID="GisBoundaryCoordinates" runat="server" />
        <asp:HiddenField ID="GisBoundaryLineCoordinates" runat="server" />
        <asp:HiddenField ID="GisBoundaryGeometryType" runat="server" />
        <p id="TenderWizardNavigationMessage" class="message" role="alert" aria-live="assertive" hidden="hidden"></p>
        <div class="tender-wizard-panel" data-wizard-step="1">
        <h2>Basic tender information</h2>
        <p class="muted">The tender reference number is assigned automatically when the draft is saved.</p>
        <div class="field"><label for="TitleText">Project title</label><asp:TextBox ID="TitleText" runat="server" />
            <span id="TitleCharacterCount" class="field-help" aria-live="polite">0 characters</span>
            <asp:RequiredFieldValidator ID="TitleRequired" runat="server" ControlToValidate="TitleText" ErrorMessage="Title is required." CssClass="validation" /></div>
        <div class="field"><label for="DescriptionText">Project description</label><asp:TextBox ID="DescriptionText" runat="server" TextMode="MultiLine" Rows="3" />
            <span id="DescriptionCharacterCount" class="field-help" aria-live="polite">0 characters</span></div>
        <div class="row">
            <asp:Panel ID="DepartmentPanel" runat="server" CssClass="field"><label for="DepartmentSelect">Department</label><asp:DropDownList ID="DepartmentSelect" runat="server" />
                <asp:RequiredFieldValidator ID="DepartmentRequired" runat="server" ControlToValidate="DepartmentSelect" InitialValue="" ErrorMessage="A valid Department must be selected." CssClass="validation" /></asp:Panel>
            <asp:Panel ID="DepartmentReadOnlyPanel" runat="server" CssClass="field" Visible="false">
                <span class="field-label">Department</span><strong><span id="DepartmentReadOnlyName"><asp:Literal ID="DepartmentReadOnlyText" runat="server" /></span></strong>
            </asp:Panel>
            <div class="field"><label for="TenderTypeSelect">Tender method</label><asp:DropDownList ID="TenderTypeSelect" runat="server" />
                <asp:RequiredFieldValidator ID="TenderTypeRequired" runat="server" ControlToValidate="TenderTypeSelect" InitialValue="" ErrorMessage="Tender method is required." CssClass="validation" /></div>
            <div class="field"><label for="TenderCategorySelect">Tender category</label><asp:DropDownList ID="TenderCategorySelect" runat="server" />
                <asp:RequiredFieldValidator ID="TenderCategoryRequired" runat="server" ControlToValidate="TenderCategorySelect" InitialValue="" ErrorMessage="Tender category is required." CssClass="validation" /></div>
        </div>
        <div class="row">
            <div class="field"><label for="FinancialYearSelect">Budgeting Financial Year</label><asp:DropDownList ID="FinancialYearSelect" runat="server" />
                <asp:RequiredFieldValidator ID="FinancialYearRequired" runat="server" ControlToValidate="FinancialYearSelect" InitialValue="" ErrorMessage="Budgeting Financial Year is required." CssClass="validation" /></div>
            <div class="field"><label for="AmountText">Estimated tender value (₹)</label><asp:TextBox ID="AmountText" runat="server" TextMode="Number" step="0.01" min="0.01" />
                <asp:RequiredFieldValidator ID="AmountRequired" runat="server" ControlToValidate="AmountText" ErrorMessage="Estimated amount is required." CssClass="validation" />
                <asp:RangeValidator ID="AmountRange" runat="server" ControlToValidate="AmountText" Type="Double" MinimumValue="0.01" MaximumValue="999999999999999" ErrorMessage="Estimated amount must be greater than zero." CssClass="validation" /></div>
        </div>
        <asp:Panel ID="FinancialYearMissingPanel" runat="server" CssClass="message" Visible="false">
            No active Budgeting Financial Years are configured. <a href="AdminMasterData.aspx">Add a Budgeting Financial Year in Master Management</a>.
        </asp:Panel>
        <asp:Panel ID="TenderDocumentUploadPanel" runat="server" Visible="false">
        <div class="field requirement-document">
            <label for="RequirementDocumentsUpload">Tender documents</label>
            <asp:FileUpload ID="RequirementDocumentsUpload" runat="server" ClientIDMode="Static" AllowMultiple="true"
                CssClass="requirement-document-input visually-hidden" accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
            <div id="RequirementDocumentDropZone" class="requirement-document-drop-zone">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 16V4m0 0L7 9m5-5 5 5M4 16v4h16v-4" /></svg>
                <strong>Drop documents here</strong>
                <span>or</span>
                <label for="RequirementDocumentsUpload" class="button secondary document-upload-trigger requirement-document-upload-trigger">Browse files</label>
            </div>
            <asp:HiddenField ID="RequirementDocumentCategories" runat="server" />
            <p class="help">Add documents one at a time or select several. Assign each to Scope of Work, Technical Requirements, or Financial Requirements. PDF, Office documents, JPEG or PNG; maximum 10 MB per file. Attached documents are saved with the tender.</p>
            <p id="RequirementDocumentsCompletionStatus" class="requirement-document-completion is-incomplete"
                role="status" aria-live="polite">0 of 3 required document categories attached.</p>
            <p id="RequirementDocumentSelectionStatus" class="upload-status" role="status" aria-live="polite" hidden="hidden"></p>
            <div id="RequirementDocumentSelectionList" class="requirement-document-list" aria-live="polite" aria-relevant="additions removals"></div>
            <asp:Panel ID="UploadedRequirementDocumentsPanel" runat="server" Visible="false">
            <h3 class="requirement-document-list-heading">Uploaded tender documents</h3>
            <div class="table-wrap requirement-document-table-wrap">
            <asp:GridView ID="RequirementDocumentsGrid" runat="server" AutoGenerateColumns="false" GridLines="None"
                CssClass="requirement-document-grid compact-grid" DataKeyNames="DocumentId"
                OnRowCommand="RequirementDocumentsGrid_RowCommand"
                EmptyDataText="No tender requirement documents uploaded yet.">
                <Columns>
                    <asp:TemplateField HeaderText="Sr. No.">
                        <HeaderStyle CssClass="grid-serial-cell" />
                        <ItemStyle CssClass="grid-serial-cell" />
                        <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="DocumentName" HeaderText="Document name" />
                    <asp:BoundField DataField="FileTypeDisplay" HeaderText="File type" />
                    <asp:BoundField DataField="FileSizeDisplay" HeaderText="File size" />
                    <asp:TemplateField HeaderText="Upload status">
                        <ItemTemplate>
                            <span class="upload-status is-ready"><%# Eval("UploadStatus") %></span>
                            <small class="requirement-document-upload-date"><%# Eval("UploadDateDisplay") %></small>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Category">
                        <ItemTemplate>
                            <asp:Literal runat="server" Text='<%# Eval("RequirementCategory") %>'
                                Visible='<%# !CanManageRequirementDocuments %>' />
                            <asp:DropDownList ID="RequirementDocumentCategorySelect" runat="server"
                                CssClass="requirement-document-category" SelectedValue='<%# Eval("RequirementCategory") %>'
                                aria-label='<%# "Category for " + Eval("DocumentName") %>'
                                Visible='<%# CanManageRequirementDocuments %>'>
                                <asp:ListItem Text="Scope of Work" Value="Scope of Work" />
                                <asp:ListItem Text="Technical Requirements" Value="Technical Requirements" />
                                <asp:ListItem Text="Financial Requirements" Value="Financial Requirements" />
                            </asp:DropDownList>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Actions">
                        <ItemStyle CssClass="document-actions-cell" />
                        <ItemTemplate>
                        <span class="document-icon-actions">
                        <asp:LinkButton runat="server" CssClass="icon-action"
                            CommandName="UpdateRequirementDocumentCategory"
                            CommandArgument='<%# Eval("DocumentId") %>' CausesValidation="false"
                            ToolTip="Save category" aria-label="Save category"
                            Visible='<%# CanManageRequirementDocuments %>'>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h12l3 3v13H4V4h1zm3 0v6h8V4M8 20v-6h8v6" /></svg>
                            <span class="sr-only">Save category</span>
                        </asp:LinkButton>
                        <asp:HyperLink runat="server" CssClass="icon-action" Target="_blank" rel="noopener"
                            NavigateUrl='<%# ResolveUrl("~/Pages/DocumentDownload.aspx?id=" + Eval("DocumentId") + "&preview=true") %>'
                            ToolTip="View document" aria-label="View document">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z" /><circle cx="12" cy="12" r="3" /></svg>
                            <span class="sr-only">View</span>
                        </asp:HyperLink>
                        <asp:HyperLink runat="server" CssClass="icon-action"
                            NavigateUrl='<%# ResolveUrl("~/Pages/DocumentDownload.aspx?id=" + Eval("DocumentId")) %>'
                            ToolTip="Download document" aria-label="Download document">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v12m0 0 5-5m-5 5-5-5M4 16v4h16v-4" /></svg>
                            <span class="sr-only">Download</span>
                        </asp:HyperLink>
                        <asp:FileUpload ID="RequirementDocumentReplacementUpload" runat="server"
                            CssClass="requirement-document-replacement visually-hidden"
                            accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
                        <asp:Panel runat="server" CssClass="requirement-document-reupload-panel"
                        Visible='<%# CanManageRequirementDocuments %>'>
                        <button type="button" class="icon-action requirement-document-reupload"
                            onclick="this.closest('tr').querySelector('.requirement-document-replacement').click();"
                            title="Re-upload this document" aria-label='<%# "Re-upload " + Eval("DocumentName") %>'>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 11a8 8 0 0 0-14.9-3M4 4v4h4m-4 5a8 8 0 0 0 14.9 3M20 20v-4h-4" /></svg>
                            <span class="sr-only">Re-upload</span>
                        </button>
                        <asp:LinkButton ID="ReplaceRequirementDocumentButton" runat="server"
                            CssClass="requirement-document-replace-submit sr-only"
                            CommandName="ReplaceRequirementDocument"
                            CommandArgument='<%# Eval("DocumentId") %>' CausesValidation="false">
                            Replace selected document
                        </asp:LinkButton>
                        </asp:Panel>
                        <asp:LinkButton runat="server" CssClass="icon-action danger" CommandName="RemoveRequirementDocument"
                            CommandArgument='<%# Eval("DocumentId") %>' CausesValidation="false"
                            OnClientClick="return confirm('Remove this tender document?');"
                            ToolTip="Remove document" aria-label="Remove document"
                            Visible='<%# CanManageRequirementDocuments %>'>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5" /></svg>
                            <span class="sr-only">Remove</span>
                        </asp:LinkButton>
                        </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
            </div>
            </asp:Panel>
            <asp:Panel ID="RequirementDocumentsEmptyState" runat="server" CssClass="requirement-document-empty">
                No tender documents uploaded yet. Add one or more files above; previously uploaded documents are kept when you add more.
            </asp:Panel>
        </div>
        </asp:Panel>
        <asp:Panel ID="LegacyRequirementDocumentUploadsPanel" runat="server" Visible="false">
        <div class="field requirement-document" hidden="hidden">
            <asp:Label runat="server" AssociatedControlID="ScopeOfWorkDocumentUpload">Scope of Work document</asp:Label>
            <asp:FileUpload ID="ScopeOfWorkDocumentUpload" runat="server" ClientIDMode="Static" CssClass="requirement-document-input visually-hidden"
                accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
            <label class="icon-action file-upload-action" for="ScopeOfWorkDocumentUpload"
                title="Upload or replace Scope of Work document" aria-label="Upload or replace Scope of Work document">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 16V4m0 0L7 9m5-5 5 5M4 16v4h16v-4" /></svg>
            </label>
            <span id="ScopeOfWorkSelectedFileName" class="help">No new file selected.</span>
            <asp:Panel ID="ScopeOfWorkCurrentDocumentPanel" runat="server" CssClass="requirement-current-document" Visible="false">
                <asp:Label ID="ScopeOfWorkCurrentFileName" runat="server" CssClass="requirement-current-file-name" />
                <asp:HyperLink ID="ScopeOfWorkViewLink" runat="server" CssClass="icon-action" Target="_blank" rel="noopener"
                    ToolTip="View Scope of Work document" aria-label="View Scope of Work document">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z" /><circle cx="12" cy="12" r="3" /></svg>
                </asp:HyperLink>
                <asp:HyperLink ID="ScopeOfWorkDownloadLink" runat="server" CssClass="icon-action"
                    ToolTip="Download Scope of Work document" aria-label="Download Scope of Work document">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v12m0 0 5-5m-5 5-5-5M4 16v4h16v-4" /></svg>
                </asp:HyperLink>
                <button type="button" class="icon-action danger" data-remove-flag="ScopeOfWorkDocumentRemoveFlag"
                    onclick="markRequirementDocumentForRemoval(this);" title="Remove Scope of Work document"
                    aria-label="Remove Scope of Work document">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5" /></svg>
                </button>
            </asp:Panel>
            <asp:HiddenField ID="ScopeOfWorkDocumentRemoveFlag" runat="server" Value="false" />
            <span class="help">PDF, Office documents, JPEG or PNG; maximum 20 MB.</span>
        </div>
        <div class="row" hidden="hidden">
            <div class="field requirement-document">
                <asp:Label runat="server" AssociatedControlID="TechnicalRequirementsDocumentUpload">Technical Requirements document</asp:Label>
                <asp:FileUpload ID="TechnicalRequirementsDocumentUpload" runat="server" ClientIDMode="Static" CssClass="requirement-document-input visually-hidden"
                    accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
                <label class="icon-action file-upload-action" for="TechnicalRequirementsDocumentUpload"
                    title="Upload or replace Technical Requirements document" aria-label="Upload or replace Technical Requirements document">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 16V4m0 0L7 9m5-5 5 5M4 16v4h16v-4" /></svg>
                </label>
                <span id="TechnicalRequirementsSelectedFileName" class="help">No new file selected.</span>
                <asp:Panel ID="TechnicalRequirementsCurrentDocumentPanel" runat="server" CssClass="requirement-current-document" Visible="false">
                    <asp:Label ID="TechnicalRequirementsCurrentFileName" runat="server" CssClass="requirement-current-file-name" />
                    <asp:HyperLink ID="TechnicalRequirementsViewLink" runat="server" CssClass="icon-action" Target="_blank" rel="noopener"
                        ToolTip="View Technical Requirements document" aria-label="View Technical Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z" /><circle cx="12" cy="12" r="3" /></svg>
                    </asp:HyperLink>
                    <asp:HyperLink ID="TechnicalRequirementsDownloadLink" runat="server" CssClass="icon-action"
                        ToolTip="Download Technical Requirements document" aria-label="Download Technical Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v12m0 0 5-5m-5 5-5-5M4 16v4h16v-4" /></svg>
                    </asp:HyperLink>
                    <button type="button" class="icon-action danger" data-remove-flag="TechnicalRequirementsDocumentRemoveFlag"
                        onclick="markRequirementDocumentForRemoval(this);" title="Remove Technical Requirements document"
                        aria-label="Remove Technical Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5" /></svg>
                    </button>
                </asp:Panel>
                <asp:HiddenField ID="TechnicalRequirementsDocumentRemoveFlag" runat="server" Value="false" />
                <span class="help">PDF, Office documents, JPEG or PNG; maximum 20 MB.</span>
            </div>
            <div class="field requirement-document">
                <asp:Label runat="server" AssociatedControlID="FinancialRequirementsDocumentUpload">Financial Requirements document</asp:Label>
                <asp:FileUpload ID="FinancialRequirementsDocumentUpload" runat="server" ClientIDMode="Static" CssClass="requirement-document-input visually-hidden"
                    accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
                <label class="icon-action file-upload-action" for="FinancialRequirementsDocumentUpload"
                    title="Upload or replace Financial Requirements document" aria-label="Upload or replace Financial Requirements document">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 16V4m0 0L7 9m5-5 5 5M4 16v4h16v-4" /></svg>
                </label>
                <span id="FinancialRequirementsSelectedFileName" class="help">No new file selected.</span>
                <asp:Panel ID="FinancialRequirementsCurrentDocumentPanel" runat="server" CssClass="requirement-current-document" Visible="false">
                    <asp:Label ID="FinancialRequirementsCurrentFileName" runat="server" CssClass="requirement-current-file-name" />
                    <asp:HyperLink ID="FinancialRequirementsViewLink" runat="server" CssClass="icon-action" Target="_blank" rel="noopener"
                        ToolTip="View Financial Requirements document" aria-label="View Financial Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z" /><circle cx="12" cy="12" r="3" /></svg>
                    </asp:HyperLink>
                    <asp:HyperLink ID="FinancialRequirementsDownloadLink" runat="server" CssClass="icon-action"
                        ToolTip="Download Financial Requirements document" aria-label="Download Financial Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v12m0 0 5-5m-5 5-5-5M4 16v4h16v-4" /></svg>
                    </asp:HyperLink>
                    <button type="button" class="icon-action danger" data-remove-flag="FinancialRequirementsDocumentRemoveFlag"
                        onclick="markRequirementDocumentForRemoval(this);" title="Remove Financial Requirements document"
                        aria-label="Remove Financial Requirements document">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5" /></svg>
                    </button>
                </asp:Panel>
                <asp:HiddenField ID="FinancialRequirementsDocumentRemoveFlag" runat="server" Value="false" />
                <span class="help">PDF, Office documents, JPEG or PNG; maximum 20 MB.</span>
            </div>
        </div>
        </asp:Panel>
        <div class="row">
            <div class="field"><label for="AdditionalConditionsText">Additional conditions</label><asp:TextBox ID="AdditionalConditionsText" runat="server" TextMode="MultiLine" Rows="3" MaxLength="4000" /></div>
            <div class="field"><label for="TermsAndConditionsText">Terms and conditions</label><asp:TextBox ID="TermsAndConditionsText" runat="server" TextMode="MultiLine" Rows="3" MaxLength="4000" /></div>
        </div>
        </div>

        <asp:Panel ID="LegacySchedulePanel" runat="server" Visible="false">
        <h2>Tender schedule dates (IST)</h2>
        <p class="muted">Enter dates only; times are not collected. Dates are optional, but submission start and closing must be entered together. When provided, follow this order: publication, submission start, submission closing, technical bid opening, then financial bid opening. A pre-bid meeting, if applicable, must be on or after publication and before closing.</p>
        <asp:Panel ID="ScheduleValidationPanel" runat="server" CssClass="message schedule-validation" Visible="false">
            <asp:Literal ID="ScheduleValidationMessage" runat="server" />
        </asp:Panel>
        <div class="row">
            <div class="field"><label for="PublicationDateText">Planned publication date</label><asp:TextBox ID="PublicationDateText" runat="server" TextMode="Date" /></div>
            <div class="field"><label for="StartText">Submission start date</label><asp:TextBox ID="StartText" runat="server" TextMode="Date" /></div>
            <div class="field"><label for="DeadlineText">Submission closing date</label><asp:TextBox ID="DeadlineText" runat="server" TextMode="Date" /></div>
            <div class="field"><label for="TechnicalBidOpeningText">Technical bid opening date</label><asp:TextBox ID="TechnicalBidOpeningText" runat="server" TextMode="Date" /></div>
            <div class="field"><label for="FinancialBidOpeningText">Financial bid opening date</label><asp:TextBox ID="FinancialBidOpeningText" runat="server" TextMode="Date" /></div>
        </div>

        <details class="tender-form-optional">
            <summary>Pre-bid meeting details</summary>
            <div class="row">
                <div class="field"><label for="PreBidMeetingText">Pre-bid meeting date</label><asp:TextBox ID="PreBidMeetingText" runat="server" TextMode="Date" /></div>
                <div class="field"><label for="PreBidLocationText">Pre-bid location</label><asp:TextBox ID="PreBidLocationText" runat="server" MaxLength="300" /></div>
            </div>
            <div class="field"><label for="PreBidDetailsText">Meeting details</label><asp:TextBox ID="PreBidDetailsText" runat="server" TextMode="MultiLine" Rows="2" MaxLength="2000" /></div>
        </details>
        </asp:Panel>

        <div class="tender-wizard-panel" data-wizard-step="2" hidden="hidden">
            <h2>Technical details and approval checklist</h2>
            <p class="muted">Record the applicable administrative and technical approval details. Tender Cell manages tender document uploads and verification.</p>
            <asp:Panel ID="TechnicalDocumentVerificationPanel" runat="server" CssClass="technical-document-verification" Visible="false">
                <h3>Tender document verification</h3>
                <div class="table-wrap">
                    <asp:GridView ID="TechnicalDocumentVerificationGrid" runat="server" AutoGenerateColumns="false"
                        GridLines="None" CssClass="compact-grid" DataKeyNames="DocumentId,TenderId"
                        OnRowCommand="TechnicalDocumentVerificationGrid_RowCommand"
                        EmptyDataText="No tender documents are available for verification.">
                        <Columns>
                            <asp:BoundField DataField="RequirementCategory" HeaderText="Category" />
                            <asp:BoundField DataField="DocumentName" HeaderText="Document" />
                            <asp:TemplateField HeaderText="File"><ItemTemplate>
                                <asp:HyperLink runat="server" Text='<%# Eval("FileName") %>'
                                    NavigateUrl='<%# ResolveUrl("~/Pages/DocumentDownload.aspx?id=" + Eval("DocumentId")) %>' />
                            </ItemTemplate></asp:TemplateField>
                            <asp:BoundField DataField="VerificationStatusText" HeaderText="Status" />
                            <asp:BoundField DataField="VerifiedByName" HeaderText="Verified by" NullDisplayText="-" />
                            <asp:BoundField DataField="VerifiedAtUtc" HeaderText="Verified at (UTC)"
                                DataFormatString="{0:dd MMM yyyy HH:mm}" NullDisplayText="-" />
                            <asp:TemplateField HeaderText="Decision and remarks"><ItemTemplate>
                                <asp:DropDownList ID="TechnicalDocumentDecision" runat="server"
                                    SelectedValue='<%# Eval("VerificationStatus") %>'>
                                    <asp:ListItem Value="">Pending</asp:ListItem>
                                    <asp:ListItem Value="Verified">Verified</asp:ListItem>
                                    <asp:ListItem Value="Not Verified">Not Verified</asp:ListItem>
                                </asp:DropDownList>
                                <asp:TextBox ID="TechnicalDocumentVerificationRemarks" runat="server"
                                    TextMode="MultiLine" MaxLength="1000" Rows="2"
                                    Text='<%# Eval("VerificationRemarks") %>' />
                                <asp:Button ID="SaveTechnicalDocumentVerificationButton" runat="server"
                                    Text="Save decision" CommandName="SaveTechnicalDocumentVerification"
                                    CommandArgument='<%# Container.DataItemIndex %>' CausesValidation="false" />
                            </ItemTemplate></asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </asp:Panel>
        <asp:Panel ID="ApprovalsWizardPanel" runat="server" data-je-only="true" Visible="false">
            <h3>Approval checklist</h3>
            <p class="approval-checklist-note">These checkboxes record JE's administrative status only. They are not a substitute for official approval documents or competent-authority approval.</p>
            <ul class="approval-checklist">
                <li class="approval-checklist-item" data-approval-card="true">
                    <div class="approval-card-heading">
                        <div class="approval-wizard-check"><asp:CheckBox ID="AdministrativeApprovalCheck" runat="server" Text="Administrative Approval" /></div>
                        <span class="approval-checklist-status is-pending" data-approval-status="true" aria-live="polite">Pending</span>
                    </div>
                    <div class="approval-card-fields">
                        <div class="field"><asp:Label runat="server" AssociatedControlID="AdministrativeApprovalReferenceText">Approval reference number</asp:Label><asp:TextBox ID="AdministrativeApprovalReferenceText" runat="server" MaxLength="100" placeholder="Approval reference number" /></div>
                        <div class="field"><asp:Label runat="server" AssociatedControlID="AdministrativeApprovalDateText">Approval date (DD-MM-YYYY)</asp:Label><asp:TextBox ID="AdministrativeApprovalDateText" runat="server" TextMode="Date" /></div>
                    </div>
                    <asp:FileUpload ID="AdministrativeApprovalDocumentUpload" runat="server" Visible="false" />
                    <asp:HyperLink ID="AdministrativeApprovalDocumentLink" runat="server" CssClass="approval-card-document-link" Visible="false" Target="_blank" rel="noopener">View current approval document</asp:HyperLink>
                </li>
                <li class="approval-checklist-item" data-approval-card="true">
                    <div class="approval-card-heading">
                        <div class="approval-wizard-check"><asp:CheckBox ID="TechnicalSanctionApprovalCheck" runat="server" Text="Technical Sanction (TS) Approval" /></div>
                        <span class="approval-checklist-status is-pending" data-approval-status="true" aria-live="polite">Pending</span>
                    </div>
                    <div class="approval-card-fields">
                        <div class="field"><asp:Label runat="server" AssociatedControlID="TechnicalSanctionApprovalReferenceText">Approval reference number</asp:Label><asp:TextBox ID="TechnicalSanctionApprovalReferenceText" runat="server" MaxLength="100" placeholder="Approval reference number" /></div>
                        <div class="field"><asp:Label runat="server" AssociatedControlID="TechnicalSanctionApprovalDateText">Approval date (DD-MM-YYYY)</asp:Label><asp:TextBox ID="TechnicalSanctionApprovalDateText" runat="server" TextMode="Date" /></div>
                    </div>
                    <asp:FileUpload ID="TechnicalSanctionApprovalDocumentUpload" runat="server" Visible="false" />
                    <asp:HyperLink ID="TechnicalSanctionApprovalDocumentLink" runat="server" CssClass="approval-card-document-link" Visible="false" Target="_blank" rel="noopener">View current approval document</asp:HyperLink>
                </li>
                <li class="approval-checklist-item" data-approval-card="true">
                    <div class="approval-card-heading">
                        <div class="approval-wizard-check"><asp:CheckBox ID="GeneralBodyApprovalCheck" runat="server" Text="General Body (GB) Approval" /></div>
                        <span class="approval-checklist-status is-pending" data-approval-status="true" aria-live="polite">Pending</span>
                    </div>
                    <div class="approval-card-fields">
                        <div class="field"><asp:Label runat="server" AssociatedControlID="GeneralBodyApprovalReferenceText">Approval reference number</asp:Label><asp:TextBox ID="GeneralBodyApprovalReferenceText" runat="server" MaxLength="100" placeholder="Approval reference number" /></div>
                        <div class="field"><asp:Label runat="server" AssociatedControlID="GeneralBodyApprovalDateText">Approval date (DD-MM-YYYY)</asp:Label><asp:TextBox ID="GeneralBodyApprovalDateText" runat="server" TextMode="Date" /></div>
                    </div>
                    <asp:FileUpload ID="GeneralBodyApprovalDocumentUpload" runat="server" Visible="false" />
                    <asp:HyperLink ID="GeneralBodyApprovalDocumentLink" runat="server" CssClass="approval-card-document-link" Visible="false" Target="_blank" rel="noopener">View current approval document</asp:HyperLink>
                </li>
                <li class="approval-checklist-item" data-approval-card="true">
                    <div class="approval-card-heading">
                        <div class="approval-wizard-check"><asp:CheckBox ID="DpdcApprovalCheck" runat="server" Text="DPDC Approval" /></div>
                        <span class="approval-checklist-status is-pending" data-approval-status="true" aria-live="polite">Pending</span>
                    </div>
                    <div class="approval-card-fields">
                        <div class="field"><asp:Label runat="server" AssociatedControlID="DpdcApprovalReferenceText">Approval reference number</asp:Label><asp:TextBox ID="DpdcApprovalReferenceText" runat="server" MaxLength="100" placeholder="Approval reference number" /></div>
                        <div class="field"><asp:Label runat="server" AssociatedControlID="DpdcApprovalDateText">Approval date (DD-MM-YYYY)</asp:Label><asp:TextBox ID="DpdcApprovalDateText" runat="server" TextMode="Date" /></div>
                    </div>
                    <asp:FileUpload ID="DpdcApprovalDocumentUpload" runat="server" Visible="false" />
                    <asp:HyperLink ID="DpdcApprovalDocumentLink" runat="server" CssClass="approval-card-document-link" Visible="false" Target="_blank" rel="noopener">View current approval document</asp:HyperLink>
                </li>
            </ul>
            <details class="tender-form-optional">
                <summary>Budget and technical sanction details</summary>
                <div class="field"><label for="BudgetInformationText">Budget information</label><asp:TextBox ID="BudgetInformationText" runat="server" TextMode="MultiLine" Rows="2" MaxLength="2000" /></div>
                <div class="row">
                    <div class="field"><label for="TechnicalSanctionNumberText">Technical sanction number</label><asp:TextBox ID="TechnicalSanctionNumberText" runat="server" MaxLength="100" /></div>
                    <div class="field"><label for="TechnicalSanctionAuthorityText">Technical sanction authority</label><asp:TextBox ID="TechnicalSanctionAuthorityText" runat="server" MaxLength="200" /></div>
                    <div class="field"><label for="TechnicalSanctionDateText">Technical sanction date</label><asp:TextBox ID="TechnicalSanctionDateText" runat="server" TextMode="Date" /></div>
                </div>
            </details>
        </asp:Panel>
        </div>

        <div class="tender-wizard-panel" data-wizard-step="3" hidden="hidden">
            <h2>GIS location details</h2>
            <p class="muted">Choose two-point selection for a line or polygon selection for an area. The map stores points in order and calculates line distance or polygon area.</p>
            <div class="row">
                <div class="field"><label for="LatitudeText">Latitude</label><asp:TextBox ID="LatitudeText" runat="server" TextMode="Number" step="0.000001" min="-90" max="90" />
                    <span class="help">From -90 to 90</span></div>
                <div class="field"><label for="LongitudeText">Longitude</label><asp:TextBox ID="LongitudeText" runat="server" TextMode="Number" step="0.000001" min="-180" max="180" />
                    <span class="help">From -180 to 180</span></div>
                <div class="field"><label for="LocationNameText">Location name / site address</label><asp:TextBox ID="LocationNameText" runat="server" MaxLength="300" /></div>
            </div>
            <div class="gis-geometry-mode field">
                <label for="GisGeometryMode">Selection mode</label>
                <select id="GisGeometryMode">
                    <option value="Polygon">Polygon selection (3 or more points)</option>
                    <option value="LineString">Two-point selection (A to B)</option>
                </select>
            </div>
            <div class="gis-map-tools" role="group" aria-label="GIS geometry selection controls">
                <button type="button" class="button" onclick="startGisAreaDrawing();" aria-label="Start selecting GIS points">Start selection</button>
                <button type="button" class="button secondary" onclick="undoGisAreaPoint();" aria-label="Undo the last boundary point">Undo point</button>
                <button type="button" class="button secondary" onclick="finishGisAreaDrawing();" aria-label="Finish the GIS boundary">Finish selection</button>
                <button type="button" class="button secondary" onclick="clearGisSelection();" aria-label="Clear all GIS points">Clear all points</button>
            </div>
            <section id="GisLinePointTools" class="gis-linear-boundary" aria-label="Two-point boundary selection" hidden="hidden">
                <h3>Two-point line selection</h3>
                <p class="help">Choose A or B, then click the map to set or reselect that endpoint.</p>
                <div class="gis-map-tools">
                    <button type="button" class="button secondary" onclick="selectGisLinePoint('A');">Select Starting Point (A)</button>
                    <button type="button" class="button secondary" onclick="selectGisLinePoint('B');">Select Ending Point (B)</button>
                    <button type="button" class="button secondary" onclick="removeGisLinePoint('A');">Remove A</button>
                    <button type="button" class="button secondary" onclick="removeGisLinePoint('B');">Remove B</button>
                </div>
                <p>Starting point A: <span id="GisLineStartSummary">Not selected</span></p>
                <p>Ending point B: <span id="GisLineEndSummary">Not selected</span></p>
                <p id="GisLineDistanceSummary" class="gis-area-summary" role="status" aria-live="polite" hidden="hidden"></p>
            </section>
            <div id="TenderLocationMap" class="tender-location-map" role="application" aria-label="Map location picker"></div>
            <p id="TenderMapStatus" class="help" role="status" aria-live="polite">Choose a mode, start selection, then click the map to add ordered points.</p>
            <ol id="GisBoundaryPointList" class="gis-boundary-point-list" aria-label="Selected GIS points"></ol>
            <p id="TenderGisAreaSummary" class="gis-area-summary" role="status" aria-live="polite" hidden="hidden"></p>
            <asp:Panel ID="GisImageUploadPanel" runat="server" CssClass="field gis-image-field" Visible="false">
                <label for="GisImageUpload">GIS / site image</label>
                <div class="gis-image-actions">
                    <asp:FileUpload ID="GisImageUpload" runat="server" accept=".jpg,.jpeg,.png,image/jpeg,image/png" Visible="false" />
                    <asp:Panel ID="ExistingGisImageActions" runat="server" CssClass="gis-image-actions" Visible="false">
                        <asp:HyperLink ID="CurrentGisImageLink" runat="server" Target="_blank" rel="noopener"
                            CssClass="icon-action" ToolTip="View current GIS image" aria-label="View current GIS image">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.2-6 9.5-6 9.5 6 9.5 6-3.2 6-9.5 6-9.5-6-9.5-6Z" /><circle cx="12" cy="12" r="2.5" /></svg>
                        </asp:HyperLink>
                        <button type="button" class="icon-action" title="Remove current GIS image" aria-label="Remove current GIS image"
                            onclick="markGisImageForRemoval();">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M10 11v6m4-6v6M6 7l1 14h10l1-14M9 7V4h6v3" /></svg>
                        </button>
                    </asp:Panel>
                </div>
                <span class="help">JPEG or PNG only; maximum 10 MB. Selecting a replacement preserves the previous image until save succeeds.</span>
                <asp:Image ID="CurrentGisImagePreview" runat="server" CssClass="gis-image-preview" Visible="false" AlternateText="Current GIS site image" />
                <img id="GisImagePreview" class="gis-image-preview" alt="Selected GIS image preview" hidden="hidden" />
            </asp:Panel>
        </div>

        <div class="tender-wizard-panel" data-wizard-step="4" hidden="hidden">
            <h2>Review and submit</h2>
            <p class="muted">Check the saved values before you continue. Use Edit to return to a section.</p>
            <div id="TenderReviewSummary" class="tender-review-summary"></div>
            <div class="tender-review-schedule" hidden="hidden" aria-hidden="true">
                <span id="ReviewPublicationDate"><asp:Literal ID="ReviewPublicationDateText" runat="server" /></span>
                <span id="ReviewSubmissionStartDate"><asp:Literal ID="ReviewSubmissionStartDateText" runat="server" /></span>
                <span id="ReviewSubmissionClosingDate"><asp:Literal ID="ReviewSubmissionClosingDateText" runat="server" /></span>
                <span id="ReviewTechnicalOpeningDate"><asp:Literal ID="ReviewTechnicalOpeningDateText" runat="server" /></span>
                <span id="ReviewFinancialOpeningDate"><asp:Literal ID="ReviewFinancialOpeningDateText" runat="server" /></span>
                <span id="ReviewPreBidMeetingDate"><asp:Literal ID="ReviewPreBidMeetingDateText" runat="server" /></span>
                <span id="ReviewPublicationWindow"><asp:Literal ID="ReviewPublicationWindowText" runat="server" /></span>
            </div>
            <p class="help">Important dates are managed by Tender Cell.</p>
            <div class="tender-wizard-actions">
                <button type="button" class="button secondary" onclick="showTenderWizardStep(1, true);">
                    Edit details
                </button>
                <asp:Button ID="CreateButton" runat="server" Text="Save as Draft" CssClass="button"
                    OnClick="CreateButton_Click" OnClientClick="return prepareTenderWizardSubmit(this, false);" />
                <asp:Button ID="SubmitTenderButton" runat="server" Text="Submit for processing" CssClass="button"
                    OnClick="CreateButton_Click" OnClientClick="return prepareTenderWizardSubmit(this, true);" />
            </div>
        </div>
        <nav class="tender-wizard-controls" aria-label="Tender form navigation">
            <button type="button" id="TenderWizardReturnToReview" class="button secondary" hidden="hidden"
                onclick="returnToTenderReview();">Return to Review &amp; Submit</button>
            <button type="button" id="TenderWizardPrevious" class="button secondary" onclick="moveTenderWizard(-1);" disabled="disabled">
                Previous
            </button>
            <button type="button" id="TenderWizardNext" class="button" onclick="moveTenderWizard(1);">
                Next
            </button>
        </nav>
    </section>
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" media="print" onload="this.media='all'" />
    <script type="text/javascript">
        (function () {
            var wizard = document.querySelector(".tender-form");
            if (!wizard) return;
            var approvalCards = wizard.querySelectorAll("[data-approval-card]");
            Array.prototype.forEach.call(approvalCards, function (card) {
                var checkbox = card.querySelector(".approval-wizard-check input[type='checkbox']");
                var status = card.querySelector("[data-approval-status]");
                if (!checkbox || !status) return;

                function updateApprovalStatus() {
                    var completed = checkbox.checked;
                    status.textContent = completed ? "Completed" : "Pending";
                    status.className = "approval-checklist-status " +
                        (completed ? "is-completed" : "is-pending");
                }

                checkbox.addEventListener("change", updateApprovalStatus);
                updateApprovalStatus();
            });
            var stepField = wizard.querySelector("input[id$='WizardCurrentStep']");
            var completedField = wizard.querySelector("input[id$='WizardCompletedStepsMask']");
            var jeAdministratorField = wizard.querySelector("input[id$='JeAdministratorFlag']");
            var verificationOnlyField = wizard.querySelector("input[id$='DocumentVerificationOnlyFlag']");
            var jeOnly = jeAdministratorField && jeAdministratorField.value === "true";
            var verificationOnly = verificationOnlyField &&
                verificationOnlyField.value === "true";
            var panels = Array.prototype.slice.call(wizard.querySelectorAll("[data-wizard-step]"))
                .filter(function (panel) { return panel.getAttribute("data-je-only") !== "true" || jeOnly; });
            var steps = panels.map(function (panel) { return panel.getAttribute("data-wizard-step"); });
            if (verificationOnly)
                steps = steps.filter(function (step) { return step === "2"; });
            var tenderMap = null;
            var returningToReview = false;
            var current = stepField ? stepField.value : "1";
            if (steps.indexOf(current) < 0) current = steps[0] || "1";

            function getPanel(step) {
                for (var i = 0; i < panels.length; i++) {
                    if (panels[i].getAttribute("data-wizard-step") === step) return panels[i];
                }
                return null;
            }

            function setMask(step, complete) {
                var mask = parseInt(completedField.value || "0", 10) || 0;
                var bit = 1 << (parseInt(step, 10) - 1);
                completedField.value = String(complete ? (mask | bit) : (mask & ~bit));
            }

            function isMarkedComplete(step) {
                var mask = parseInt(completedField.value || "0", 10) || 0;
                return (mask & (1 << (parseInt(step, 10) - 1))) !== 0;
            }

            function updateCharacterCounts() {
                var title = wizard.querySelector("[id$='TitleText']");
                var description = wizard.querySelector("[id$='DescriptionText']");
                var titleCount = document.getElementById("TitleCharacterCount");
                var descriptionCount = document.getElementById("DescriptionCharacterCount");
                if (title && titleCount) titleCount.textContent = title.value.length + " characters";
                if (description && descriptionCount) descriptionCount.textContent = description.value.length + " characters";
            }

            var requirementUpload = wizard.querySelector("[id$='RequirementDocumentsUpload']");
            var requirementCategoriesField = wizard.querySelector("[id$='RequirementDocumentCategories']");
            var requirementSelectionList = document.getElementById("RequirementDocumentSelectionList");
            var requirementDropZone = document.getElementById("RequirementDocumentDropZone");
            var requirementSelectionStatus = document.getElementById("RequirementDocumentSelectionStatus");
            var selectedRequirementFiles = [];

            function showRequirementSelectionStatus(message, isError) {
                if (!requirementSelectionStatus) return;
                requirementSelectionStatus.textContent = message || "";
                requirementSelectionStatus.hidden = !message;
                requirementSelectionStatus.classList.toggle("is-error", !!isError);
            }

            function requirementDocumentCategories() {
                var categories = [];
                var grid = wizard.querySelector("[id$='RequirementDocumentsGrid']");
                if (grid) {
                    Array.prototype.forEach.call(grid.querySelectorAll("tr"), function (row) {
                        var cells = row.querySelectorAll("td");
                        if (cells.length > 5) {
                            var categoryCell = cells[5];
                            var categorySelect = categoryCell.querySelector("select");
                            categories.push(categorySelect
                                ? categorySelect.value : categoryCell.textContent.trim());
                        }
                    });
                }
                selectedRequirementFiles.forEach(function (item) {
                    if (item.category) categories.push(item.category);
                });
                return categories;
            }

            function requirementDocumentsAreComplete() {
                var required = ["Scope of Work", "Technical Requirements", "Financial Requirements"];
                var categories = requirementDocumentCategories();
                return required.every(function (category) {
                    return categories.indexOf(category) >= 0;
                }) && selectedRequirementFiles.every(function (item) { return !!item.category; });
            }

            function updateRequirementDocumentsStatus() {
                var required = ["Scope of Work", "Technical Requirements", "Financial Requirements"];
                var categories = requirementDocumentCategories();
                var completedCategories = required.filter(function (category) {
                    return categories.indexOf(category) >= 0;
                }).length;
                var complete = completedCategories === required.length &&
                    selectedRequirementFiles.every(function (item) { return !!item.category; });
                var hasUncategorizedFile = selectedRequirementFiles.some(function (item) {
                    return !item.category;
                });
                var completionStatus = document.getElementById("RequirementDocumentsCompletionStatus");
                var emptyState = wizard.querySelector("[id$='RequirementDocumentsEmptyState']");

                if (completionStatus) {
                    completionStatus.classList.toggle("is-complete", complete);
                    completionStatus.classList.toggle("is-incomplete", !complete);
                    completionStatus.textContent = complete
                        ? "Complete — all 3 required document categories are attached."
                        : (hasUncategorizedFile
                            ? "Assign a category to each attached document. " + completedCategories +
                                " of 3 required categories are covered."
                            : completedCategories + " of 3 required document categories attached.");
                }
                if (emptyState)
                    emptyState.hidden = selectedRequirementFiles.length > 0;
            }

            function requirementFileExtension(file) {
                var name = file && file.name ? file.name : "";
                var separator = name.lastIndexOf(".");
                return separator < 0 ? "" : name.substring(separator).toLowerCase();
            }

            function requirementFileType(file) {
                var extension = requirementFileExtension(file);
                if (extension === ".pdf") return "PDF";
                if (extension === ".doc" || extension === ".docx") return "Word";
                if (extension === ".xls" || extension === ".xlsx") return "Excel";
                if (extension === ".jpg" || extension === ".jpeg") return "JPEG";
                if (extension === ".png") return "PNG";
                return extension.replace(".", "").toUpperCase();
            }

            function requirementFileSize(bytes) {
                if (bytes < 1024 * 1024) return Math.max(1, Math.round(bytes / 1024)) + " KB";
                return (bytes / (1024 * 1024)).toFixed(1) + " MB";
            }

            function requirementFileValidationError(file) {
                var allowed = [".pdf", ".doc", ".docx", ".xls", ".xlsx", ".jpg", ".jpeg", ".png"];
                var extension = requirementFileExtension(file);
                if (!file || file.size <= 0) return " is empty.";
                if (file.size > 10 * 1024 * 1024) return " exceeds the 10 MB per-file limit.";
                if (allowed.indexOf(extension) < 0) return " has an unsupported file extension.";
                if (file.type && file.type !== "application/octet-stream") {
                    var mimeTypes = {
                        ".pdf": ["application/pdf"],
                        ".doc": ["application/msword"],
                        ".docx": ["application/vnd.openxmlformats-officedocument.wordprocessingml.document", "application/zip"],
                        ".xls": ["application/vnd.ms-excel"],
                        ".xlsx": ["application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/zip"],
                        ".jpg": ["image/jpeg", "image/pjpeg"],
                        ".jpeg": ["image/jpeg", "image/pjpeg"],
                        ".png": ["image/png"]
                    };
                    if (mimeTypes[extension].indexOf(file.type.toLowerCase()) < 0)
                        return " has a MIME type that does not match its extension.";
                }
                return "";
            }

            function syncRequirementUploadInput() {
                if (!requirementUpload) return;
                var transfer = new DataTransfer();
                selectedRequirementFiles.forEach(function (entry) {
                    transfer.items.add(entry.file);
                });
                requirementUpload.files = transfer.files;
            }

            function renderRequirementUploads() {
                if (requirementCategoriesField)
                    requirementCategoriesField.value = JSON.stringify(selectedRequirementFiles.map(function (entry) {
                        return entry.category;
                    }));
                updateRequirementDocumentsStatus();
                if (!requirementSelectionList) return;
                requirementSelectionList.textContent = "";
                if (!selectedRequirementFiles.length) return;

                var table = document.createElement("table");
                table.className = "requirement-document-selection-grid";
                table.innerHTML = "<thead><tr><th scope='col'>Sr. No.</th><th scope='col'>Document name</th>" +
                    "<th scope='col'>File type</th><th scope='col'>File size</th><th scope='col'>Category</th>" +
                    "<th scope='col'>Upload status</th><th scope='col'>Actions</th></tr></thead>";
                var body = document.createElement("tbody");
                selectedRequirementFiles.forEach(function (item, index) {
                    var row = document.createElement("tr");
                    var serial = document.createElement("td");
                    serial.className = "grid-serial-cell";
                    serial.textContent = String(index + 1);
                    row.appendChild(serial);
                    var fileCell = document.createElement("td");
                    var name = document.createElement("span");
                    name.textContent = item.file.name;
                    name.className = "requirement-document-selection-name";
                    fileCell.appendChild(name);
                    row.appendChild(fileCell);
                    var typeCell = document.createElement("td");
                    typeCell.textContent = requirementFileType(item.file);
                    row.appendChild(typeCell);
                    var sizeCell = document.createElement("td");
                    sizeCell.textContent = requirementFileSize(item.file.size);
                    row.appendChild(sizeCell);
                    var category = document.createElement("select");
                    category.setAttribute("aria-label", "Category for " + item.file.name);
                    category.className = "requirement-document-category";
                    [["", "Select document category"], ["Scope of Work", "Scope of Work"],
                     ["Technical Requirements", "Technical Requirements"],
                     ["Financial Requirements", "Financial Requirements"]].forEach(function (optionData) {
                        var option = document.createElement("option");
                        option.value = optionData[0];
                        option.textContent = optionData[1];
                        category.appendChild(option);
                    });
                    category.value = item.category;
                    category.addEventListener("change", function () {
                        selectedRequirementFiles[index].category = category.value;
                        if (requirementCategoriesField)
                            requirementCategoriesField.value = JSON.stringify(selectedRequirementFiles.map(function (entry) {
                                return entry.category;
                            }));
                        updateRequirementDocumentsStatus();
                        render();
                    });
                    var categoryCell = document.createElement("td");
                    categoryCell.appendChild(category);
                    row.appendChild(categoryCell);
                    var status = document.createElement("span");
                    status.className = "upload-status is-ready";
                    status.textContent = item.status || "Attached";
                    var statusCell = document.createElement("td");
                    statusCell.appendChild(status);
                    row.appendChild(statusCell);

                    var actionsCell = document.createElement("td");
                    actionsCell.className = "document-actions-cell";
                    var actions = document.createElement("span");
                    actions.className = "document-icon-actions";
                    var remove = document.createElement("button");
                    remove.type = "button";
                    remove.className = "icon-action danger";
                    remove.title = "Remove selected file";
                    remove.setAttribute("aria-label", "Remove " + item.file.name + " from upload");
                    remove.innerHTML = "<svg viewBox='0 0 24 24' aria-hidden='true'><path d='M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5' /></svg>" +
                            "<span class='sr-only'>Remove</span>";
                    remove.addEventListener("click", function () {
                        selectedRequirementFiles.splice(index, 1);
                        syncRequirementUploadInput();
                        renderRequirementUploads();
                        render();
                    });
                    actions.appendChild(remove);
                    actionsCell.appendChild(actions);
                    row.appendChild(actionsCell);
                    body.appendChild(row);
                });
                table.appendChild(body);
                var heading = document.createElement("h3");
                heading.className = "requirement-document-list-heading";
                heading.textContent = "Attached documents";
                requirementSelectionList.appendChild(heading);
                requirementSelectionList.appendChild(table);
            }

            function addRequirementFiles(files) {
                var errors = [];
                Array.prototype.forEach.call(files || [], function (file) {
                    var error = requirementFileValidationError(file);
                    if (error) {
                        errors.push(file.name + error);
                        return;
                    }
                    selectedRequirementFiles.push({ file: file, category: "", status: "Attached" });
                });
                syncRequirementUploadInput();
                renderRequirementUploads();
                render();
                showRequirementSelectionStatus(errors.join(" "), errors.length > 0);
            }

            if (requirementUpload) requirementUpload.addEventListener("change", function () {
                var newlySelectedFiles = Array.prototype.slice.call(requirementUpload.files || []);
                requirementUpload.value = "";
                addRequirementFiles(newlySelectedFiles);
            });
            if (requirementDropZone && requirementUpload) {
                ["dragenter", "dragover"].forEach(function (eventName) {
                    requirementDropZone.addEventListener(eventName, function (event) {
                        event.preventDefault();
                        requirementDropZone.classList.add("is-dragging");
                    });
                });
                ["dragleave", "drop"].forEach(function (eventName) {
                    requirementDropZone.addEventListener(eventName, function (event) {
                        event.preventDefault();
                        requirementDropZone.classList.remove("is-dragging");
                    });
                });
                requirementDropZone.addEventListener("drop", function (event) {
                    addRequirementFiles(event.dataTransfer && event.dataTransfer.files);
                });
            }

            var replacementUploads = wizard.querySelectorAll(".requirement-document-replacement");
            Array.prototype.forEach.call(replacementUploads, function (input) {
                input.addEventListener("change", function () {
                    var file = input.files && input.files[0];
                    if (!file) return;
                    var error = requirementFileValidationError(file);
                    if (error) {
                        window.alert(file.name + error);
                        input.value = "";
                        return;
                    }
                    var row = input.closest("tr");
                    var submit = row && row.querySelector(".requirement-document-replace-submit");
                    if (submit) submit.click();
                });
            });

            function stepIsComplete(step) {
                var panel = getPanel(step);
                if (!panel) return false;
                if (step === "1") {
                    var title = panel.querySelector("[id$='TitleText']");
                    var method = panel.querySelector("[id$='TenderTypeSelect']");
                    var category = panel.querySelector("[id$='TenderCategorySelect']");
                    var department = panel.querySelector("[id$='DepartmentSelect']");
                    var year = panel.querySelector("[id$='FinancialYearSelect']");
                    var amount = panel.querySelector("[id$='AmountText']");
                    return title && title.value.trim().length > 0 &&
                        method && method.value &&
                        category && category.value && year && year.value && amount &&
                        amount.value !== "" && Number(amount.value) > 0 &&
                        (!department || !department.offsetParent || department.value);
                }
                if (step === "2") return true;
                if (step === "3") {
                    if (geometryTypeField && geometryTypeField.value === "Incomplete") return false;
                    if (lineBoundaryField && lineBoundaryField.value) {
                        try {
                            var lineGeometry = JSON.parse(lineBoundaryField.value);
                            if (lineGeometry.type !== "LineString" ||
                                !Array.isArray(lineGeometry.coordinates) ||
                                lineGeometry.coordinates.length !== 2 ||
                                !Array.isArray(lineGeometry.coordinates[0]) ||
                                !Array.isArray(lineGeometry.coordinates[1]) ||
                                lineGeometry.coordinates[0].length !== 2 ||
                                lineGeometry.coordinates[1].length !== 2 ||
                                lineGeometry.coordinates[0][0] === lineGeometry.coordinates[1][0] &&
                                lineGeometry.coordinates[0][1] === lineGeometry.coordinates[1][1]) return false;
                        } catch (error) {
                            return false;
                        }
                    }
                    if (boundaryField && boundaryField.value) {
                        try {
                            var polygonCoordinates = JSON.parse(boundaryField.value);
                            if (!Array.isArray(polygonCoordinates) || polygonCoordinates.length < 4 ||
                                JSON.stringify(polygonCoordinates[0]) !==
                                JSON.stringify(polygonCoordinates[polygonCoordinates.length - 1]))
                                return false;
                            var distinctPolygonPoints = {};
                            polygonCoordinates.slice(0, -1).forEach(function (coordinate) {
                                if (Array.isArray(coordinate) && coordinate.length === 2 &&
                                    isFinite(Number(coordinate[0])) && isFinite(Number(coordinate[1])))
                                    distinctPolygonPoints[coordinate[0] + "," + coordinate[1]] = true;
                            });
                            if (Object.keys(distinctPolygonPoints).length < 3) return false;
                        } catch (error) {
                            return false;
                        }
                    }
                    var latitude = panel.querySelector("[id$='LatitudeText']");
                    var longitude = panel.querySelector("[id$='LongitudeText']");
                    if (!latitude || !longitude) return true;
                    if ((latitude.value === "") !== (longitude.value === "")) return false;
                    if (latitude.value === "") return true;
                    return latitude.checkValidity() && longitude.checkValidity() &&
                        isFinite(Number(latitude.value)) && Number(latitude.value) >= -90 &&
                        Number(latitude.value) <= 90 && isFinite(Number(longitude.value)) &&
                        Number(longitude.value) >= -180 && Number(longitude.value) <= 180;
                }
                return true;
            }

            function setNavigationMessage(message) {
                var status = document.getElementById("TenderWizardNavigationMessage");
                if (!status) return;
                status.textContent = message || "";
                status.hidden = !message;
            }

            function navigateToStep(step) {
                var targetIndex = steps.indexOf(String(step));
                var currentIndex = steps.indexOf(current);
                if (targetIndex < 0) return;
                if (targetIndex > currentIndex) {
                    for (var i = currentIndex; i < targetIndex; i++) {
                        if (!stepIsComplete(steps[i])) {
                            var blockedPanel = getPanel(steps[i]);
                            var message = steps[i] === "1"
                                ? "Complete the required basic tender information before continuing."
                                : (steps[i] === "3"
                                    ? "Complete the GIS geometry or enter both valid coordinates, or leave both blank, before continuing."
                                    : "Complete the current step before continuing.");
                            setNavigationMessage(message);
                            current = steps[i];
                            render();
                            if (blockedPanel) wizard.scrollIntoView({ behavior: "smooth", block: "start" });
                            return;
                        }
                        setMask(steps[i], true);
                    }
                } else if (stepIsComplete(current)) {
                    setMask(current, true);
                }
                setNavigationMessage("");
                current = String(step);
                render();
                wizard.scrollIntoView({ behavior: "smooth", block: "start" });
            }

            function render() {
                panels.forEach(function (panel) {
                    panel.hidden = panel.getAttribute("data-wizard-step") !== current;
                });
                if (stepField) stepField.value = current;
                var allNavItems = Array.prototype.slice.call(wizard.querySelectorAll("[data-wizard-nav]"));
                allNavItems.forEach(function (item) {
                    var step = item.getAttribute("data-wizard-nav");
                    item.hidden = (item.getAttribute("data-je-only") === "true" && !jeOnly) ||
                        steps.indexOf(step) < 0;
                });
                var navItems = allNavItems.filter(function (item) { return !item.hidden; });
                var activeIndex = Math.max(0, steps.indexOf(current));
                var progressInset = 50 / navItems.length;
                var completedCount = 0;
                for (var completedStepIndex = 0; completedStepIndex < steps.length; completedStepIndex++) {
                    var completedStep = steps[completedStepIndex];
                    if (completedStep === current ||
                        !isMarkedComplete(completedStep) || !stepIsComplete(completedStep)) break;
                    completedCount++;
                }
                var progressBar = document.getElementById("TenderWizardProgress");
                if (progressBar) {
                    progressBar.style.setProperty("--progress-inset", progressInset + "%");
                    progressBar.style.setProperty("--progress-columns", navItems.length);
                    progressBar.style.setProperty("--progress-width",
                        (navItems.length > 1 ? Math.max(0, completedCount - 1) / (navItems.length - 1) *
                            (100 - 2 * progressInset) : 0) + "%");
                    progressBar.setAttribute("aria-label",
                        "Tender creation progress, step " + (activeIndex + 1) + " of " + navItems.length);
                }
                navItems.forEach(function (item, index) {
                    var step = item.getAttribute("data-wizard-nav");
                    var button = item.querySelector("button");
                    button.querySelector("span").textContent = String(index + 1);
                    var label = item.querySelector("small");
                    var complete = index < completedCount;
                    item.classList.toggle("is-active", step === current);
                    item.classList.toggle("is-complete", complete);
                    if (step === current) button.setAttribute("aria-current", "step");
                    else button.removeAttribute("aria-current");
                    label.textContent = complete ? "Complete" : (step === current ? "In progress" : "Not started");
                    button.disabled = step === current;
                    button.onclick = function () { navigateToStep(step); };
                });
                var previous = document.getElementById("TenderWizardPrevious");
                var next = document.getElementById("TenderWizardNext");
                var atFirst = steps.indexOf(current) === 0;
                var atLast = steps.indexOf(current) === steps.length - 1;
                var returnToReviewButton = document.getElementById("TenderWizardReturnToReview");
                if (returnToReviewButton) {
                    if (current === "4") returningToReview = false;
                    returnToReviewButton.hidden = !returningToReview || current === "4";
                }
                previous.disabled = atFirst;
                next.hidden = atLast;
                var review = document.getElementById("TenderReviewSummary");
                if (review) renderTenderReviewSummary(review, {
                    form: wizard,
                    boundaryField: boundaryField,
                    lineBoundaryField: lineBoundaryField
                });
                if (current === "3" && tenderMap)
                    window.setTimeout(function () { tenderMap.invalidateSize(); }, 0);
            }

            window.showTenderWizardStep = function (step) {
                if (arguments.length > 1 && arguments[1]) returningToReview = true;
                navigateToStep(step);
            };
            window.returnToTenderReview = function () {
                if (returningToReview) navigateToStep("4");
            };
            window.moveTenderWizard = function (direction) {
                var index = steps.indexOf(current);
                var target = Math.max(0, Math.min(steps.length - 1, index + direction));
                navigateToStep(steps[target]);
            };
            window.prepareTenderWizardSubmit = function (button, submit) {
                if (!stepIsComplete("1")) {
                    setNavigationMessage("Complete the required basic tender information before saving.");
                    current = "1";
                    render();
                    wizard.scrollIntoView({ behavior: "smooth", block: "start" });
                    return false;
                }
                if (stepField) stepField.value = "4";
                button.setAttribute("aria-busy", "true");
                return true;
            };
            wizard.addEventListener("input", function () {
                updateCharacterCounts();
                setMask(current, stepIsComplete(current));
                render();
            });
            wizard.addEventListener("change", function () {
                setMask(current, stepIsComplete(current));
                render();
            });
            updateCharacterCounts();
            renderRequirementUploads();
            render();

            [
                ["ScopeOfWorkDocumentUpload", "ScopeOfWorkSelectedFileName"],
                ["TechnicalRequirementsDocumentUpload", "TechnicalRequirementsSelectedFileName"],
                ["FinancialRequirementsDocumentUpload", "FinancialRequirementsSelectedFileName"]
            ].forEach(function (entry) {
                var input = wizard.querySelector("[id$='" + entry[0] + "']");
                var name = document.getElementById(entry[1]);
                if (input && name) input.addEventListener("change", function () {
                    var flag = wizard.querySelector("input[id$='" + entry[0].replace("Upload", "RemoveFlag") + "']");
                    if (flag) flag.value = "false";
                    var currentDocument = input.parentNode.querySelector(".requirement-current-document");
                    if (currentDocument) currentDocument.classList.remove("is-marked-for-removal");
                    name.textContent = input.files && input.files.length
                        ? "Selected: " + input.files[0].name : "No new file selected.";
                });
            });
            window.markRequirementDocumentForRemoval = function (button) {
                if (!window.confirm("Remove this requirement document when the tender is saved?")) return;
                var flag = wizard.querySelector("input[id$='" + button.getAttribute("data-remove-flag") + "']");
                if (flag) flag.value = "true";
                var currentDocument = button.closest(".requirement-current-document");
                if (currentDocument) currentDocument.classList.add("is-marked-for-removal");
            };

            var latitude = wizard.querySelector("[id$='LatitudeText']");
            var longitude = wizard.querySelector("[id$='LongitudeText']");
            var boundaryField = wizard.querySelector("input[id$='GisBoundaryCoordinates']");
            var lineBoundaryField = wizard.querySelector("input[id$='GisBoundaryLineCoordinates']");
            var geometryTypeField = wizard.querySelector("input[id$='GisBoundaryGeometryType']");
            var geometryModeSelect = document.getElementById("GisGeometryMode");
            var linePointTools = document.getElementById("GisLinePointTools");
            var boundaryPointList = document.getElementById("GisBoundaryPointList");
            var imageInput = wizard.querySelector("[id$='GisImageUpload']");
            var preview = document.getElementById("GisImagePreview");
            var mapStatus = document.getElementById("TenderMapStatus");
            var areaSummary = document.getElementById("TenderGisAreaSummary");
            var selectedBoundary = [];
            var draftBoundary = [];
            var boundaryLayer = null;
            var draftLayer = null;
            var lineLayer = null;
            var lineStartMarker = null;
            var lineEndMarker = null;
            var lineStartPoint = null;
            var lineEndPoint = null;
            var lineSelectionTarget = "";
            var drawingArea = false;
            var boundaryAreaSquareMeters = null;
            var generatedGisMapImage = false;
            var attachingGeneratedGisMapImage = false;
            var gisImageCaptureSequence = 0;
            var gisImagePreviewUrl = null;
            if (geometryTypeField && geometryModeSelect) {
                if (geometryTypeField.value === "LineString")
                    geometryModeSelect.value = "LineString";
                geometryModeSelect.addEventListener("change", function () {
                    if (linePointTools) linePointTools.hidden = geometryModeSelect.value !== "LineString";
                    if (mapStatus) mapStatus.textContent = geometryModeSelect.value === "LineString"
                        ? "Choose A and B, then click the map once for each endpoint."
                        : "Start selection, click at least three points around the site, then finish the polygon.";
                });
                if (linePointTools)
                    linePointTools.hidden = geometryModeSelect.value !== "LineString";
            }
            if (imageInput && preview) imageInput.addEventListener("change", function () {
                var file = imageInput.files && imageInput.files[0];
                if (!file) return;
                if (!/^image\/(jpeg|png)$/i.test(file.type) || file.size > 10 * 1024 * 1024) {
                    generatedGisMapImage = false;
                    gisImageCaptureSequence++;
                    imageInput.value = "";
                    if (gisImagePreviewUrl) URL.revokeObjectURL(gisImagePreviewUrl);
                    gisImagePreviewUrl = null;
                    preview.removeAttribute("src");
                    preview.hidden = true;
                    window.alert("Choose a JPEG or PNG image no larger than 10 MB.");
                    return;
                }
                if (!attachingGeneratedGisMapImage) {
                    generatedGisMapImage = false;
                    gisImageCaptureSequence++;
                }
                if (gisImagePreviewUrl) URL.revokeObjectURL(gisImagePreviewUrl);
                gisImagePreviewUrl = URL.createObjectURL(file);
                preview.src = gisImagePreviewUrl;
                preview.hidden = false;
            });
            window.markGisImageForRemoval = function () {
                var flag = wizard.querySelector("input[id$='RemoveGisImageFlag']");
                if (flag) flag.value = "true";
                var currentImage = wizard.querySelector("[id$='CurrentGisImageLink']");
                if (currentImage) currentImage.hidden = true;
            };
            function initializeTenderMap() {
                if (!window.L || !latitude || !longitude) {
                    if (mapStatus) mapStatus.textContent = "Map selection is unavailable; enter valid coordinates manually.";
                    return;
                }
                var initialLat = parseFloat(latitude.value);
                var initialLng = parseFloat(longitude.value);
                var hasLocation = isFinite(initialLat) && isFinite(initialLng);
                tenderMap = L.map("TenderLocationMap").setView(
                    hasLocation ? [initialLat, initialLng] : [17.6599, 75.9064],
                    hasLocation ? 14 : 11);
                L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
                    maxZoom: 19, crossOrigin: true, attribution: "&copy; OpenStreetMap contributors"
                }).addTo(tenderMap);
                var centroidMarker = hasLocation ? L.marker([initialLat, initialLng]).addTo(tenderMap) : null;

                function renderDraftBoundary() {
                    if (draftLayer) tenderMap.removeLayer(draftLayer);
                    draftLayer = null;
                    if (draftBoundary.length >= 3)
                        draftLayer = L.polygon(draftBoundary, { color: "#7c3aed", dashArray: "6 6" }).addTo(tenderMap);
                    else if (draftBoundary.length >= 2)
                        draftLayer = L.polyline(draftBoundary, { color: "#7c3aed", dashArray: "6 6" }).addTo(tenderMap);
                    else if (draftBoundary.length === 1)
                        draftLayer = L.circleMarker(draftBoundary[0], { radius: 6, color: "#7c3aed" }).addTo(tenderMap);
                    renderBoundaryPointList(draftBoundary, true);
                    if (mapStatus && drawingArea)
                        mapStatus.textContent = draftBoundary.length + " point(s) selected. Add at least three, then finish.";
                }

                function setBoundaryLayer(points, fitMap) {
                    if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                    boundaryLayer = null;
                    if (points.length >= 3)
                        boundaryLayer = L.polygon(points, { color: "#166534", fillOpacity: 0.18 }).addTo(tenderMap);
                    else if (points.length === 2)
                        boundaryLayer = L.polyline(points, { color: "#0f766e", weight: 5 }).addTo(tenderMap);
                    if (fitMap && boundaryLayer)
                        tenderMap.fitBounds(boundaryLayer.getBounds(), { padding: [24, 24], animate: false });
                }

                function renderBoundaryPointList(points, draft) {
                    if (!boundaryPointList) return;
                    boundaryPointList.textContent = "";
                    points.forEach(function (point, index) {
                        var item = document.createElement("li");
                        var coordinate = document.createElement("span");
                        coordinate.textContent = (index + 1) + ". " + point[0].toFixed(6) +
                            ", " + point[1].toFixed(6);
                        item.appendChild(coordinate);
                        var remove = document.createElement("button");
                        remove.type = "button";
                        remove.className = "icon-action danger";
                        remove.title = "Remove point " + (index + 1);
                        remove.setAttribute("aria-label", "Remove point " + (index + 1));
                        remove.innerHTML = "<svg viewBox='0 0 24 24' aria-hidden='true'><path d='M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5' /></svg>";
                        remove.addEventListener("click", function () {
                            removeGisAreaPoint(index, draft);
                        });
                        item.appendChild(remove);
                        boundaryPointList.appendChild(item);
                    });
                }

                function renderGisLine() {
                    if (lineLayer) tenderMap.removeLayer(lineLayer);
                    if (lineStartMarker) tenderMap.removeLayer(lineStartMarker);
                    if (lineEndMarker) tenderMap.removeLayer(lineEndMarker);
                    lineStartMarker = lineStartPoint
                        ? L.circleMarker(lineStartPoint, { radius: 7, color: "#1d4ed8", fillColor: "#ffffff", fillOpacity: 1 })
                            .bindTooltip("A - Starting point").addTo(tenderMap)
                        : null;
                    lineEndMarker = lineEndPoint
                        ? L.circleMarker(lineEndPoint, { radius: 7, color: "#b91c1c", fillColor: "#ffffff", fillOpacity: 1 })
                            .bindTooltip("B - Ending point").addTo(tenderMap)
                        : null;
                    lineLayer = lineStartPoint && lineEndPoint
                        ? L.polyline([lineStartPoint, lineEndPoint], { color: "#0f766e", weight: 5 }).addTo(tenderMap)
                        : null;
                    var startSummary = document.getElementById("GisLineStartSummary");
                    var endSummary = document.getElementById("GisLineEndSummary");
                    if (startSummary) startSummary.textContent = lineStartPoint
                        ? lineStartPoint[0].toFixed(6) + ", " + lineStartPoint[1].toFixed(6) : "Not selected";
                    if (endSummary) endSummary.textContent = lineEndPoint
                        ? lineEndPoint[0].toFixed(6) + ", " + lineEndPoint[1].toFixed(6) : "Not selected";
                    var distanceSummary = document.getElementById("GisLineDistanceSummary");
                    if (distanceSummary) {
                        if (lineStartPoint && lineEndPoint) {
                            var earthRadius = 6371008.8;
                            var radians = Math.PI / 180;
                            var deltaLatitude = (lineEndPoint[0] - lineStartPoint[0]) * radians;
                            var deltaLongitude = (lineEndPoint[1] - lineStartPoint[1]) * radians;
                            var startLatitudeRadians = lineStartPoint[0] * radians;
                            var endLatitudeRadians = lineEndPoint[0] * radians;
                            var haversine = Math.sin(deltaLatitude / 2) * Math.sin(deltaLatitude / 2) +
                                Math.cos(startLatitudeRadians) * Math.cos(endLatitudeRadians) *
                                Math.sin(deltaLongitude / 2) * Math.sin(deltaLongitude / 2);
                            haversine = Math.max(0, Math.min(1, haversine));
                            var distance = 2 * earthRadius * Math.atan2(
                                Math.sqrt(haversine), Math.sqrt(1 - haversine));
                            distanceSummary.textContent = "A–B distance: " + distance.toLocaleString(undefined,
                                { maximumFractionDigits: 1 }) + " m";
                            distanceSummary.hidden = false;
                        } else {
                            distanceSummary.textContent = "";
                            distanceSummary.hidden = true;
                        }
                    }
                    if (lineBoundaryField) {
                        if (!lineStartPoint && !lineEndPoint) lineBoundaryField.value = "";
                        else {
                            var coordinates = [];
                            if (lineStartPoint) coordinates.push([Number(lineStartPoint[1].toFixed(6)), Number(lineStartPoint[0].toFixed(6))]);
                            if (lineEndPoint) coordinates.push([Number(lineEndPoint[1].toFixed(6)), Number(lineEndPoint[0].toFixed(6))]);
                            lineBoundaryField.value = JSON.stringify({
                                type: coordinates.length === 2 ? "LineString" : "PendingLineString",
                                coordinates: coordinates
                            });
                        }
                    }
                    if (geometryTypeField) {
                        if (lineStartPoint && lineEndPoint) geometryTypeField.value = "LineString";
                        else if (lineStartPoint || lineEndPoint) geometryTypeField.value = "Incomplete";
                        else geometryTypeField.value = boundaryField && boundaryField.value ? "Polygon" : "";
                    }
                    if (lineStartPoint && lineEndPoint) {
                        if (boundaryField) boundaryField.value = "";
                        selectedBoundary = [];
                        boundaryAreaSquareMeters = null;
                        if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                        boundaryLayer = null;
                        if (areaSummary) {
                            areaSummary.textContent = "";
                            areaSummary.hidden = true;
                        }
                        latitude.readOnly = false;
                        longitude.readOnly = false;
                        latitude.value = ((lineStartPoint[0] + lineEndPoint[0]) / 2).toFixed(6);
                        longitude.value = ((lineStartPoint[1] + lineEndPoint[1]) / 2).toFixed(6);
                        var lineCenter = [
                            (lineStartPoint[0] + lineEndPoint[0]) / 2,
                            (lineStartPoint[1] + lineEndPoint[1]) / 2
                        ];
                        if (centroidMarker) centroidMarker.setLatLng(lineCenter);
                        else centroidMarker = L.marker(lineCenter).addTo(tenderMap);
                        renderBoundaryPointList([], false);
                    } else if (lineStartPoint || lineEndPoint) {
                        if (centroidMarker) tenderMap.removeLayer(centroidMarker);
                        centroidMarker = null;
                        latitude.value = "";
                        longitude.value = "";
                    }
                }

                window.selectGisLinePoint = function (pointName) {
                    if (!tenderMap || drawingArea) {
                        if (mapStatus) mapStatus.textContent = "Finish or clear the in-progress polygon before selecting a line point.";
                        return;
                    }
                    if (geometryModeSelect) geometryModeSelect.value = "LineString";
                    if (linePointTools) linePointTools.hidden = false;
                    lineSelectionTarget = pointName === "B" ? "B" : "A";
                    if (boundaryField && boundaryField.value) {
                        selectedBoundary = [];
                        boundaryField.value = "";
                        boundaryAreaSquareMeters = null;
                        if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                        boundaryLayer = null;
                        if (areaSummary) {
                            areaSummary.textContent = "";
                            areaSummary.hidden = true;
                        }
                        latitude.readOnly = false;
                        longitude.readOnly = false;
                        latitude.value = "";
                        longitude.value = "";
                        if (centroidMarker) tenderMap.removeLayer(centroidMarker);
                        centroidMarker = null;
                        renderBoundaryPointList([], false);
                    }
                    if (geometryTypeField) geometryTypeField.value = "Incomplete";
                    if (mapStatus) mapStatus.textContent = "Click the map to set or reselect point " + lineSelectionTarget + ".";
                    render();
                };
                window.removeGisLinePoint = function (pointName) {
                    if (pointName === "B") lineEndPoint = null;
                    else lineStartPoint = null;
                    lineSelectionTarget = "";
                    renderGisLine();
                    if (mapStatus) mapStatus.textContent = lineStartPoint || lineEndPoint
                        ? "One point remains. Select the missing endpoint to complete the line."
                        : "Both line points were removed.";
                    render();
                };
                window.clearGisLineBoundary = function () {
                    lineSelectionTarget = "";
                    lineStartPoint = null;
                    lineEndPoint = null;
                    renderGisLine();
                    if (mapStatus) mapStatus.textContent = "Two-point line selection cleared.";
                    render();
                };

                function calculateBoundaryArea(points) {
                    var earthRadius = 6378137;
                    var twiceArea = 0;
                    var referenceLatitude = 0;
                    for (var i = 0; i < points.length - 1; i++)
                        referenceLatitude += points[i][0];
                    referenceLatitude /= points.length - 1;
                    var longitudeScale = Math.cos(referenceLatitude * Math.PI / 180);
                    var centroidX = 0, centroidY = 0, centroidCrossSum = 0;
                    for (var j = 0; j < points.length - 1; j++) {
                        var latitude1 = points[j][0] * Math.PI / 180;
                        var longitude1 = points[j][1] * Math.PI / 180;
                        var latitude2 = points[j + 1][0] * Math.PI / 180;
                        var longitude2 = points[j + 1][1] * Math.PI / 180;
                        twiceArea += (longitude2 - longitude1) *
                            (2 + Math.sin(latitude1) + Math.sin(latitude2));

                        var x1 = earthRadius * longitude1 * longitudeScale;
                        var y1 = earthRadius * latitude1;
                        var x2 = earthRadius * longitude2 * longitudeScale;
                        var y2 = earthRadius * latitude2;
                        var cross = x1 * y2 - x2 * y1;
                        centroidCrossSum += cross;
                        centroidX += (x1 + x2) * cross;
                        centroidY += (y1 + y2) * cross;
                    }
                    var squareMeters = Math.abs(twiceArea) * earthRadius * earthRadius / 2;
                    if (!isFinite(squareMeters) || squareMeters <= 0 ||
                        !isFinite(centroidCrossSum) || Math.abs(centroidCrossSum) < 0.000001)
                        return null;
                    var centroidLongitude = (centroidX / (3 * centroidCrossSum)) /
                        (earthRadius * longitudeScale) * 180 / Math.PI;
                    var centroidLatitude = (centroidY / (3 * centroidCrossSum)) /
                        earthRadius * 180 / Math.PI;
                    if (!isFinite(centroidLatitude) || !isFinite(centroidLongitude))
                        return null;
                    return {
                        squareMeters: squareMeters,
                        latitude: centroidLatitude,
                        longitude: centroidLongitude
                    };
                }

                function formatArea(squareMeters) {
                    if (squareMeters >= 10000)
                        return (squareMeters / 10000).toLocaleString(undefined, { maximumFractionDigits: 2 }) + " hectares";
                    return squareMeters.toLocaleString(undefined, { maximumFractionDigits: 2 }) + " m²";
                }

                function captureSelectedAreaMap() {
                    if (!imageInput || !preview || !tenderMap || !selectedBoundary.length) return;
                    if (imageInput.files && imageInput.files.length && !generatedGisMapImage) {
                        if (mapStatus) mapStatus.textContent =
                            "Boundary selected. Your uploaded GIS image is kept; upload a replacement if needed.";
                        return;
                    }

                    var captureSequence = ++gisImageCaptureSequence;
                    var mapElement = document.getElementById("TenderLocationMap");
                    var mapBounds = mapElement.getBoundingClientRect();
                    if (!mapBounds.width || !mapBounds.height) {
                        if (mapStatus) mapStatus.textContent =
                            "Boundary saved, but the map image could not be captured because the map is not visible.";
                        return;
                    }

                    var visibleTiles = Array.prototype.slice.call(mapElement.querySelectorAll("img.leaflet-tile"))
                        .filter(function (tile) {
                            var bounds = tile.getBoundingClientRect();
                            return bounds.width && bounds.height &&
                                bounds.right > mapBounds.left && bounds.left < mapBounds.right &&
                                bounds.bottom > mapBounds.top && bounds.top < mapBounds.bottom;
                        });
                    if (!visibleTiles.length) {
                        if (mapStatus) mapStatus.textContent =
                            "Boundary saved, but no map tiles are available to capture. Check the map connection.";
                        return;
                    }

                    if (mapStatus) mapStatus.textContent = "Capturing the selected area map image…";
                    Promise.all(visibleTiles.map(function (tile) {
                        return new Promise(function (resolve) {
                            if (tile.complete) {
                                resolve();
                                return;
                            }
                            var settled = false;
                            var finish = function () {
                                if (settled) return;
                                settled = true;
                                tile.removeEventListener("load", finish);
                                tile.removeEventListener("error", finish);
                                resolve();
                            };
                            tile.addEventListener("load", finish);
                            tile.addEventListener("error", finish);
                            window.setTimeout(finish, 8000);
                        });
                    })).then(function () {
                        if (captureSequence !== gisImageCaptureSequence || !selectedBoundary.length) return;
                        if (visibleTiles.some(function (tile) { return !tile.complete || !tile.naturalWidth; })) {
                            if (mapStatus) mapStatus.textContent =
                                "Boundary saved, but some map tiles could not be loaded. Upload a GIS image manually or retry.";
                            return;
                        }

                        var scale = 2;
                        var canvas = document.createElement("canvas");
                        canvas.width = Math.round(mapBounds.width * scale);
                        canvas.height = Math.round(mapBounds.height * scale);
                        var context = canvas.getContext("2d");
                        if (!context) {
                            if (mapStatus) mapStatus.textContent =
                                "Boundary saved, but this browser could not create the map image.";
                            return;
                        }
                        context.scale(scale, scale);
                        context.fillStyle = "#f8fafc";
                        context.fillRect(0, 0, mapBounds.width, mapBounds.height);
                        try {
                            visibleTiles.forEach(function (tile) {
                                var tileBounds = tile.getBoundingClientRect();
                                context.drawImage(tile, tileBounds.left - mapBounds.left,
                                    tileBounds.top - mapBounds.top, tileBounds.width, tileBounds.height);
                            });
                        } catch (error) {
                            if (mapStatus) mapStatus.textContent =
                                "Boundary saved, but the map tiles cannot be included in an image. Upload a GIS image manually.";
                            return;
                        }

                        var boundaryPoints = selectedBoundary.map(function (point) {
                            return tenderMap.latLngToContainerPoint(L.latLng(point[0], point[1]));
                        });
                        context.beginPath();
                        context.moveTo(boundaryPoints[0].x, boundaryPoints[0].y);
                        for (var pointIndex = 1; pointIndex < boundaryPoints.length; pointIndex++)
                            context.lineTo(boundaryPoints[pointIndex].x, boundaryPoints[pointIndex].y);
                        context.closePath();
                        context.fillStyle = "rgba(22, 101, 52, 0.22)";
                        context.strokeStyle = "#166534";
                        context.lineWidth = 3;
                        context.fill();
                        context.stroke();

                        var centroid = tenderMap.latLngToContainerPoint([
                            Number(latitude.value), Number(longitude.value)
                        ]);
                        context.beginPath();
                        context.arc(centroid.x, centroid.y, 6, 0, Math.PI * 2);
                        context.fillStyle = "#b91c1c";
                        context.fill();
                        context.strokeStyle = "#ffffff";
                        context.lineWidth = 2;
                        context.stroke();

                        context.font = "12px Arial, sans-serif";
                        context.textBaseline = "bottom";
                        var attribution = "© OpenStreetMap contributors";
                        var attributionWidth = context.measureText(attribution).width;
                        context.fillStyle = "rgba(255, 255, 255, 0.88)";
                        context.fillRect(mapBounds.width - attributionWidth - 14,
                            mapBounds.height - 23, attributionWidth + 10, 19);
                        context.fillStyle = "#334155";
                        context.fillText(attribution, mapBounds.width - attributionWidth - 9,
                            mapBounds.height - 8);

                        canvas.toBlob(function (blob) {
                            if (captureSequence !== gisImageCaptureSequence || !selectedBoundary.length) return;
                            if (!blob) {
                                if (mapStatus) mapStatus.textContent =
                                    "Boundary saved, but the map image could not be generated. Upload a GIS image manually.";
                                return;
                            }
                            try {
                                var file = new File([blob], "gis-area-map.png", {
                                    type: "image/png", lastModified: Date.now()
                                });
                                var transfer = new DataTransfer();
                                transfer.items.add(file);
                                imageInput.files = transfer.files;
                                if (!imageInput.files || imageInput.files.length !== 1)
                                    throw new Error("The generated map image could not be attached.");
                                generatedGisMapImage = true;
                                attachingGeneratedGisMapImage = true;
                                try {
                                    imageInput.dispatchEvent(new Event("change", { bubbles: true }));
                                } finally {
                                    attachingGeneratedGisMapImage = false;
                                }
                                if (!imageInput.files || imageInput.files.length !== 1 ||
                                    imageInput.files[0].name !== file.name)
                                    throw new Error("The generated map image did not pass upload validation.");
                                if (mapStatus) mapStatus.textContent =
                                    "Selected area map image captured and ready to save with this tender.";
                            } catch (error) {
                                generatedGisMapImage = false;
                                if (mapStatus) mapStatus.textContent =
                                    "Boundary saved, but the generated map image could not be attached. Upload a GIS image manually.";
                            }
                        }, "image/png");
                    }).catch(function () {
                        if (captureSequence === gisImageCaptureSequence && mapStatus)
                            mapStatus.textContent =
                                "Boundary saved, but the selected area map image could not be generated. Upload a GIS image manually.";
                    });
                }

                function applyBoundary(points) {
                    var result = calculateBoundaryArea((points.map(function (point) {
                        return [point[0], point[1]];
                    })).concat([[points[0][0], points[0][1]]]));
                    if (!result) {
                        if (mapStatus) mapStatus.textContent = "This boundary cannot be measured. Redraw it with a non-crossing shape.";
                        return false;
                    }
                    if (boundaryField) boundaryField.value = JSON.stringify(points.map(function (point) {
                        return [Number(point[1].toFixed(6)), Number(point[0].toFixed(6))];
                    }).concat([[Number(points[0][1].toFixed(6)), Number(points[0][0].toFixed(6))]]));
                    if (lineBoundaryField) lineBoundaryField.value = "";
                    lineStartPoint = null;
                    lineEndPoint = null;
                    lineSelectionTarget = "";
                    if (geometryTypeField) geometryTypeField.value = "Polygon";
                    selectedBoundary = points.slice();
                    boundaryAreaSquareMeters = result.squareMeters;
                    latitude.value = result.latitude.toFixed(6);
                    longitude.value = result.longitude.toFixed(6);
                    latitude.readOnly = true;
                    longitude.readOnly = true;
                    if (centroidMarker) centroidMarker.setLatLng([result.latitude, result.longitude]);
                    else centroidMarker = L.marker([result.latitude, result.longitude]).addTo(tenderMap);
                    setBoundaryLayer(selectedBoundary, true);
                    renderBoundaryPointList(selectedBoundary, false);
                    renderGisLine();
                    if (areaSummary) {
                        areaSummary.textContent = "Selected area: " + formatArea(boundaryAreaSquareMeters) +
                            " · centroid " + latitude.value + ", " + longitude.value;
                        areaSummary.hidden = false;
                    }
                    if (mapStatus) mapStatus.textContent = "Boundary selected. The displayed coordinates are its calculated centroid.";
                    render();
                    captureSelectedAreaMap();
                    return true;
                }

                window.startGisAreaDrawing = function () {
                    if (!tenderMap) {
                        if (mapStatus) mapStatus.textContent = "Map selection is unavailable; verify the map connection and retry.";
                        return;
                    }
                    if (geometryModeSelect && geometryModeSelect.value === "LineString") {
                        window.selectGisLinePoint("A");
                        return;
                    }
                    lineSelectionTarget = "";
                    lineStartPoint = null;
                    lineEndPoint = null;
                    if (lineBoundaryField) lineBoundaryField.value = "";
                    renderGisLine();
                    drawingArea = true;
                    draftBoundary = [];
                    selectedBoundary = [];
                    boundaryAreaSquareMeters = null;
                    if (boundaryField) boundaryField.value = "";
                    if (geometryTypeField) geometryTypeField.value = "Incomplete";
                    if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                    boundaryLayer = null;
                    if (areaSummary) {
                        areaSummary.textContent = "";
                        areaSummary.hidden = true;
                    }
                    latitude.readOnly = false;
                    longitude.readOnly = false;
                    latitude.value = "";
                    longitude.value = "";
                    if (centroidMarker) tenderMap.removeLayer(centroidMarker);
                    centroidMarker = null;
                    if (draftLayer) tenderMap.removeLayer(draftLayer);
                    draftLayer = null;
                    tenderMap.doubleClickZoom.disable();
                    renderBoundaryPointList([], true);
                    if (linePointTools) linePointTools.hidden = true;
                    if (mapStatus) mapStatus.textContent = "Click at least three points around the site boundary.";
                };
                window.undoGisAreaPoint = function () {
                    if (drawingArea && draftBoundary.length) {
                        draftBoundary.pop();
                        renderDraftBoundary();
                        return;
                    }
                    if (selectedBoundary.length) {
                        removeGisAreaPoint(selectedBoundary.length - 1, false);
                        return;
                    }
                    if (lineEndPoint) window.removeGisLinePoint("B");
                    else if (lineStartPoint) window.removeGisLinePoint("A");
                };
                window.finishGisAreaDrawing = function () {
                    if (geometryModeSelect && geometryModeSelect.value === "LineString") {
                        if (!lineStartPoint || !lineEndPoint) {
                            if (mapStatus) mapStatus.textContent = "Select both A and B to finish the two-point line.";
                            if (geometryTypeField) geometryTypeField.value = "Incomplete";
                            return;
                        }
                        if (mapStatus) mapStatus.textContent = "Two-point LineString selected. Distance is shown below.";
                        if (geometryTypeField) geometryTypeField.value = "LineString";
                        render();
                        return;
                    }
                    if (!drawingArea) {
                        if (mapStatus) mapStatus.textContent = "Choose Start selection before selecting polygon points.";
                        return;
                    }
                    if (draftBoundary.length < 3) {
                        if (mapStatus) mapStatus.textContent = "Select at least three points to finish the boundary.";
                        return;
                    }
                    var finished = draftBoundary.slice();
                    drawingArea = false;
                    draftBoundary = [];
                    if (draftLayer) tenderMap.removeLayer(draftLayer);
                    draftLayer = null;
                    tenderMap.doubleClickZoom.enable();
                    applyBoundary(finished);
                };
                function clearGisArea(skipConfirmation) {
                    if (!skipConfirmation &&
                        !window.confirm("Clear the selected GIS boundary and its calculated area?")) return;
                    gisImageCaptureSequence++;
                    var removedGeneratedMapImage = generatedGisMapImage;
                    drawingArea = false;
                    draftBoundary = [];
                    selectedBoundary = [];
                    boundaryAreaSquareMeters = null;
                    if (draftLayer) tenderMap.removeLayer(draftLayer);
                    draftLayer = null;
                    if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                    boundaryLayer = null;
                    if (boundaryField) boundaryField.value = "";
                    if (geometryTypeField) geometryTypeField.value = "";
                    renderBoundaryPointList([], false);
                    if (generatedGisMapImage) {
                        imageInput.value = "";
                        generatedGisMapImage = false;
                        if (gisImagePreviewUrl) URL.revokeObjectURL(gisImagePreviewUrl);
                        gisImagePreviewUrl = null;
                        preview.removeAttribute("src");
                        preview.hidden = true;
                    }
                    latitude.readOnly = false;
                    longitude.readOnly = false;
                    if (areaSummary) {
                        areaSummary.textContent = "";
                        areaSummary.hidden = true;
                    }
                    if (mapStatus) mapStatus.textContent = removedGeneratedMapImage
                        ? "Boundary and generated map image cleared. Coordinates may be entered manually or a new boundary drawn."
                        : "Boundary cleared. Coordinates may be entered manually or a new boundary drawn.";
                    tenderMap.doubleClickZoom.enable();
                    render();
                }
                window.clearGisArea = function () { clearGisArea(false); };
                window.clearGisSelection = function () {
                    if (!window.confirm("Clear all selected GIS points and geometry?")) return;
                    clearGisArea(true);
                    lineStartPoint = null;
                    lineEndPoint = null;
                    lineSelectionTarget = "";
                    if (lineBoundaryField) lineBoundaryField.value = "";
                    if (geometryTypeField) geometryTypeField.value = "";
                    if (centroidMarker) tenderMap.removeLayer(centroidMarker);
                    centroidMarker = null;
                    renderGisLine();
                    if (latitude) latitude.value = "";
                    if (longitude) longitude.value = "";
                    if (mapStatus) mapStatus.textContent = "All selected points and geometry were cleared.";
                    render();
                };
                function removeGisAreaPoint(index, draft) {
                    var points = draft ? draftBoundary : selectedBoundary;
                    if (index < 0 || index >= points.length) return;
                    points.splice(index, 1);
                    if (draft) {
                        renderDraftBoundary();
                        if (geometryTypeField) geometryTypeField.value = "Incomplete";
                        return;
                    }
                    if (points.length >= 3) {
                        applyBoundary(points);
                        return;
                    }
                    if (boundaryLayer) tenderMap.removeLayer(boundaryLayer);
                    boundaryLayer = null;
                    if (areaSummary) {
                        areaSummary.textContent = "";
                        areaSummary.hidden = true;
                    }
                    boundaryAreaSquareMeters = null;
                    latitude.readOnly = false;
                    longitude.readOnly = false;
                    if (boundaryField) boundaryField.value = "";
                    if (points.length === 2) {
                        lineStartPoint = points[0].slice();
                        lineEndPoint = points[1].slice();
                        if (geometryModeSelect) geometryModeSelect.value = "LineString";
                        if (linePointTools) linePointTools.hidden = false;
                        renderGisLine();
                        if (mapStatus) mapStatus.textContent = "Two points remain; the geometry is now a LineString.";
                    } else if (points.length === 1) {
                        lineStartPoint = points[0].slice();
                        lineEndPoint = null;
                        if (geometryModeSelect) geometryModeSelect.value = "LineString";
                        if (linePointTools) linePointTools.hidden = false;
                        renderGisLine();
                        if (mapStatus) mapStatus.textContent = "One point remains. Add the second endpoint to complete the line.";
                    } else {
                        lineStartPoint = null;
                        lineEndPoint = null;
                        renderGisLine();
                        if (boundaryPointList) boundaryPointList.textContent = "";
                        if (mapStatus) mapStatus.textContent = "No geometry selected.";
                    }
                    render();
                }

                tenderMap.on("click", function (event) {
                    if (drawingArea) {
                        if (draftBoundary.length >= 500) {
                            if (mapStatus) mapStatus.textContent = "A polygon can contain up to 500 selected points.";
                            return;
                        }
                        draftBoundary.push([event.latlng.lat, event.latlng.lng]);
                        if (geometryTypeField) geometryTypeField.value = "Incomplete";
                        renderDraftBoundary();
                        return;
                    }
                    if (lineSelectionTarget) {
                        if (lineSelectionTarget === "A") lineStartPoint = [event.latlng.lat, event.latlng.lng];
                        else lineEndPoint = [event.latlng.lat, event.latlng.lng];
                        var selectedTarget = lineSelectionTarget;
                        lineSelectionTarget = "";
                        renderGisLine();
                        if (mapStatus) mapStatus.textContent = "Point " + selectedTarget +
                            " selected. Choose the other endpoint or reselect either point.";
                        render();
                    }
                });
                if (boundaryField && boundaryField.value) {
                    try {
                        var storedCoordinates = JSON.parse(boundaryField.value);
                        if (Array.isArray(storedCoordinates) && storedCoordinates.length >= 4) {
                            selectedBoundary = storedCoordinates.slice(0, -1).map(function (coordinate) {
                                return [Number(coordinate[1]), Number(coordinate[0])];
                            });
                            var storedResult = calculateBoundaryArea(storedCoordinates.map(function (coordinate) {
                                return [Number(coordinate[1]), Number(coordinate[0])];
                            }));
                            if (storedResult && selectedBoundary.every(function (point) {
                                return isFinite(point[0]) && isFinite(point[1]);
                            })) {
                                boundaryAreaSquareMeters = storedResult.squareMeters;
                                latitude.value = storedResult.latitude.toFixed(6);
                                longitude.value = storedResult.longitude.toFixed(6);
                                latitude.readOnly = true;
                                longitude.readOnly = true;
                                setBoundaryLayer(selectedBoundary, true);
                                if (centroidMarker) centroidMarker.setLatLng([storedResult.latitude, storedResult.longitude]);
                                else centroidMarker = L.marker([storedResult.latitude, storedResult.longitude]).addTo(tenderMap);
                                if (areaSummary) {
                                    areaSummary.textContent = "Selected area: " + formatArea(boundaryAreaSquareMeters) +
                                        " · centroid " + latitude.value + ", " + longitude.value;
                                    areaSummary.hidden = false;
                                }
                                if (geometryTypeField && !geometryTypeField.value)
                                    geometryTypeField.value = "Polygon";
                                renderBoundaryPointList(selectedBoundary, false);
                            }
                        }
                    } catch (error) {
                        if (mapStatus) mapStatus.textContent = "The saved boundary could not be displayed; redraw it to replace.";
                    }
                }
                if (lineBoundaryField && lineBoundaryField.value &&
                    (!geometryTypeField || !geometryTypeField.value || geometryTypeField.value === "LineString")) {
                    try {
                        var savedLine = JSON.parse(lineBoundaryField.value);
                        if (savedLine && savedLine.type === "LineString" &&
                            Array.isArray(savedLine.coordinates) && savedLine.coordinates.length === 2) {
                            lineStartPoint = [Number(savedLine.coordinates[0][1]), Number(savedLine.coordinates[0][0])];
                            lineEndPoint = [Number(savedLine.coordinates[1][1]), Number(savedLine.coordinates[1][0])];
                            if (lineStartPoint.every(isFinite) && lineEndPoint.every(isFinite)) {
                                renderGisLine();
                                if (geometryModeSelect) geometryModeSelect.value = "LineString";
                                if (linePointTools) linePointTools.hidden = false;
                                if (!hasLocation)
                                    tenderMap.fitBounds(L.latLngBounds([lineStartPoint, lineEndPoint]),
                                        { padding: [24, 24], animate: false });
                            }
                        }
                    } catch (error) {
                        if (mapStatus) mapStatus.textContent = "The saved two-point boundary could not be displayed.";
                    }
                }
                [latitude, longitude].forEach(function (input) {
                    input.addEventListener("change", function () {
                        if (selectedBoundary.length) return;
                        var lat = parseFloat(latitude.value), lng = parseFloat(longitude.value);
                        if (!isFinite(lat) || !isFinite(lng) || lat < -90 || lat > 90 || lng < -180 || lng > 180) return;
                        var point = [lat, lng];
                        if (!centroidMarker) centroidMarker = L.marker(point).addTo(tenderMap);
                        else centroidMarker.setLatLng(point);
                        tenderMap.setView(point, 14);
                    });
                });
                if (current === "3")
                    window.setTimeout(function () { tenderMap.invalidateSize(); }, 0);
            }
            if (window.L) {
                initializeTenderMap();
            } else {
                var leafletScript = document.createElement("script");
                leafletScript.src = "https://unpkg.com/leaflet@1.9.4/dist/leaflet.js";
                leafletScript.async = true;
                leafletScript.onload = initializeTenderMap;
                leafletScript.onerror = function () {
                    if (mapStatus)
                        mapStatus.textContent = "Interactive map could not be loaded; enter valid coordinates manually.";
                };
                document.head.appendChild(leafletScript);
            }
        }());

        function renderTenderReviewSummary(container, state) {
            var form = state.form;
            var groups = [
                { number: 1, title: "Tender Details", step: "1", fields: [
                    ["Project title", "TitleText"], ["Description", "DescriptionText"],
                    ["Department", "DepartmentSelect"], ["Tender type", "TenderTypeSelect"],
                    ["Tender category", "TenderCategorySelect"],
                    ["Planned publication date", "ReviewPublicationDate"],
                    ["Submission start date", "ReviewSubmissionStartDate"],
                    ["Submission closing date", "ReviewSubmissionClosingDate"],
                    ["Technical bid opening date", "ReviewTechnicalOpeningDate"],
                    ["Financial bid opening date", "ReviewFinancialOpeningDate"],
                    ["Pre-bid meeting date", "ReviewPreBidMeetingDate"],
                    ["Publication window", "ReviewPublicationWindow"],
                    ["Additional conditions", "AdditionalConditionsText"],
                    ["Terms and conditions", "TermsAndConditionsText"]
                ] },
                { number: 2, title: "Technical Details & Approvals", step: "2", fields: [
                    ["Administrative Approval", "AdministrativeApprovalCheck"],
                    ["Administrative approval reference", "AdministrativeApprovalReferenceText"],
                    ["Administrative approval date", "AdministrativeApprovalDateText"],
                    ["Technical Sanction", "TechnicalSanctionApprovalCheck"],
                    ["Technical sanction reference", "TechnicalSanctionApprovalReferenceText"],
                    ["Technical sanction date", "TechnicalSanctionApprovalDateText"],
                    ["General Body Approval", "GeneralBodyApprovalCheck"],
                    ["General Body approval reference", "GeneralBodyApprovalReferenceText"],
                    ["General Body approval date", "GeneralBodyApprovalDateText"],
                    ["DPDC Approval", "DpdcApprovalCheck"],
                    ["DPDC approval reference", "DpdcApprovalReferenceText"],
                    ["DPDC approval date", "DpdcApprovalDateText"],
                    ["Budget information", "BudgetInformationText"],
                    ["Technical sanction number", "TechnicalSanctionNumberText"],
                    ["Technical sanction authority", "TechnicalSanctionAuthorityText"]
                ], files: [
                    ["Administrative approval document", "AdministrativeApprovalDocumentUpload", "AdministrativeApprovalDocumentLink"],
                    ["Technical sanction document", "TechnicalSanctionApprovalDocumentUpload", "TechnicalSanctionApprovalDocumentLink"],
                    ["General Body approval document", "GeneralBodyApprovalDocumentUpload", "GeneralBodyApprovalDocumentLink"],
                    ["DPDC approval document", "DpdcApprovalDocumentUpload", "DpdcApprovalDocumentLink"]
                ] },
                { number: 3, title: "Financial Details", step: "1", fields: [
                    ["Budgeting Financial Year", "FinancialYearSelect"],
                    ["Estimated tender value", "AmountText"]
                ] },
                { number: 4, title: "GIS / Project Location", step: "3", fields: [
                    ["Project location", "LocationNameText"], ["Latitude", "LatitudeText"],
                    ["Longitude", "LongitudeText"]
                ], files: [["GIS / site image", "GisImageUpload", "CurrentGisImageLink"]] }
            ];
            function fieldRow(item) {
                var input = document.querySelector("[id$='" + item[1] + "']");
                if (!input && item[1] === "DepartmentSelect")
                    input = document.getElementById("DepartmentReadOnlyName");
                if (!input) return "";
                var value = input.tagName === "SELECT"
                    ? (input.selectedIndex >= 0 ? input.options[input.selectedIndex].text : "")
                    : (input.type === "checkbox" ? (input.checked ? "Approved" : "Pending") :
                        (typeof input.value === "undefined" ? input.textContent : input.value));
                return "<div class='tender-review-row'><dt>" + escapeTenderReviewText(item[0]) +
                    "</dt><dd>" + escapeTenderReviewText(value || "Not provided") + "</dd></div>";
            }
            function fileRow(entry) {
                var input = document.querySelector("[id$='" + entry[1] + "']");
                var existing = document.querySelector("[id$='" + entry[2] + "']");
                var fileName = input && input.files && input.files.length
                    ? input.files[0].name
                    : (existing && !existing.hidden ? existing.textContent : "Not uploaded");
                return "<div class='tender-review-row'><dt>" + escapeTenderReviewText(entry[0]) +
                    "</dt><dd>" + escapeTenderReviewText(fileName || "Not uploaded") + "</dd></div>";
            }
            function groupComplete(group) {
                if (group.number === 1)
                    return form.querySelector("[id$='TitleText']").value.trim().length > 0 &&
                        !!form.querySelector("[id$='TenderTypeSelect']").value &&
                        !!form.querySelector("[id$='TenderCategorySelect']").value;
                if (group.number === 2) {
                    var names = ["AdministrativeApprovalCheck", "TechnicalSanctionApprovalCheck",
                        "GeneralBodyApprovalCheck", "DpdcApprovalCheck"];
                    return names.every(function (name) {
                        var input = form.querySelector("[id$='" + name + "']");
                        return input && input.checked;
                    });
                }
                if (group.number === 3)
                    return !!form.querySelector("[id$='FinancialYearSelect']").value &&
                        Number(form.querySelector("[id$='AmountText']").value) > 0;
                var latitude = form.querySelector("[id$='LatitudeText']");
                var longitude = form.querySelector("[id$='LongitudeText']");
                return !!form.querySelector("[id$='LocationNameText']").value.trim() ||
                    !!(state.boundaryField && state.boundaryField.value) ||
                    !!(state.lineBoundaryField && state.lineBoundaryField.value) ||
                    !!(latitude && latitude.value && longitude && longitude.value);
            }
            var groupMarkup = groups.map(function (group) {
                var rows = (group.fields || []).map(fieldRow);
                (group.files || []).forEach(function (entry) { rows.push(fileRow(entry)); });
                if (group.number === 4) {
                    var selectedArea = document.getElementById("TenderGisAreaSummary");
                    if (selectedArea && !selectedArea.hidden)
                        rows.push("<div class='tender-review-row'><dt>Selected area</dt><dd>" +
                            escapeTenderReviewText(selectedArea.textContent) + "</dd></div>");
                    var lineStart = document.getElementById("GisLineStartSummary");
                    var lineEnd = document.getElementById("GisLineEndSummary");
                    if (lineStart && lineEnd) {
                        rows.push("<div class='tender-review-row'><dt>Starting Point A</dt><dd>" +
                            escapeTenderReviewText(lineStart.textContent) + "</dd></div>");
                        rows.push("<div class='tender-review-row'><dt>Ending Point B</dt><dd>" +
                            escapeTenderReviewText(lineEnd.textContent) + "</dd></div>");
                    }
                }
                rows = rows.filter(Boolean);
                if (!rows.length) return "";
                var complete = groupComplete(group);
                return "<details class='tender-review-section'" + (group.number === 1 ? " open" : "") +
                    "><summary><span>Section " + group.number + " — " +
                    escapeTenderReviewText(group.title) + "</span><span class='tender-review-status " +
                    (complete ? "is-complete" : "is-incomplete") + "'>" +
                    (complete ? "Complete" : "Incomplete") + "</span></summary><button type='button' class='button secondary' " +
                    "onclick='showTenderWizardStep(" + escapeTenderReviewText(group.step) + ", true" +
                    ")' aria-label='Edit " + escapeTenderReviewText(group.title) + "'>Edit section</button>" +
                    "<dl class='tender-review-fields'>" + rows.join("") + "</dl></details>";
            }).join("");
            var method = document.querySelector("[id$='TenderTypeSelect']");
            var offlineNote = method && method.value === "Offline"
                ? "<p class='message'>Offline tender: contractors must submit physical bids. Online applications are disabled.</p>" : "";
            container.innerHTML = "<div class='tender-review-grid'>" + groupMarkup + "</div>" + offlineNote;
        }

        function escapeTenderReviewText(value) {
            var element = document.createElement("span");
            element.textContent = String(value);
            return element.innerHTML;
        }
    </script>
</asp:Content>
