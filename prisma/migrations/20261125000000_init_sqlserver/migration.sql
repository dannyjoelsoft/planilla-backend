BEGIN TRY

BEGIN TRAN;

-- CreateTable
CREATE TABLE [dbo].[users] (
    [id] NVARCHAR(1000) NOT NULL,
    [email] NVARCHAR(1000) NOT NULL,
    [passwordHash] NVARCHAR(1000) NOT NULL,
    [nombres] NVARCHAR(1000) NOT NULL,
    [apellidos] NVARCHAR(1000) NOT NULL,
    [dni] NVARCHAR(1000) NOT NULL,
    [rol] NVARCHAR(1000) NOT NULL CONSTRAINT [users_rol_df] DEFAULT 'USUARIO',
    [empresaId] NVARCHAR(1000),
    [areaId] NVARCHAR(1000),
    [proyDef] NVARCHAR(1000) NOT NULL CONSTRAINT [users_proyDef_df] DEFAULT '',
    [proyectos] NVARCHAR(1000) NOT NULL CONSTRAINT [users_proyectos_df] DEFAULT '[]',
    [emailTo] NVARCHAR(1000) NOT NULL CONSTRAINT [users_emailTo_df] DEFAULT '[]',
    [emailCc] NVARCHAR(1000) NOT NULL CONSTRAINT [users_emailCc_df] DEFAULT '[]',
    [bank] NVARCHAR(1000) NOT NULL CONSTRAINT [users_bank_df] DEFAULT 'BCP',
    [accountNumber] NVARCHAR(1000) NOT NULL CONSTRAINT [users_accountNumber_df] DEFAULT '',
    [currency] NVARCHAR(1000) NOT NULL CONSTRAINT [users_currency_df] DEFAULT 'SOLES',
    [activo] BIT NOT NULL CONSTRAINT [users_activo_df] DEFAULT 1,
    [signaturePath] NVARCHAR(1000),
    [consentPdfPath] NVARCHAR(1000),
    [consentAt] DATETIME2,
    [createdAt] DATETIME2 NOT NULL CONSTRAINT [users_createdAt_df] DEFAULT CURRENT_TIMESTAMP,
    [updatedAt] DATETIME2 NOT NULL,
    CONSTRAINT [users_pkey] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [users_email_key] UNIQUE NONCLUSTERED ([email]),
    CONSTRAINT [users_dni_key] UNIQUE NONCLUSTERED ([dni])
);

-- CreateTable
CREATE TABLE [dbo].[refresh_tokens] (
    [id] NVARCHAR(1000) NOT NULL,
    [userId] NVARCHAR(1000) NOT NULL,
    [tokenHash] NVARCHAR(1000) NOT NULL,
    [expiresAt] DATETIME2 NOT NULL,
    [createdAt] DATETIME2 NOT NULL CONSTRAINT [refresh_tokens_createdAt_df] DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT [refresh_tokens_pkey] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [refresh_tokens_tokenHash_key] UNIQUE NONCLUSTERED ([tokenHash])
);

-- CreateTable
CREATE TABLE [dbo].[empresas] (
    [id] NVARCHAR(1000) NOT NULL,
    [razon] NVARCHAR(1000) NOT NULL,
    [ruc] NVARCHAR(1000) NOT NULL CONSTRAINT [empresas_ruc_df] DEFAULT '',
    [direccion] NVARCHAR(1000) NOT NULL CONSTRAINT [empresas_direccion_df] DEFAULT '',
    [logoPath] NVARCHAR(1000),
    CONSTRAINT [empresas_pkey] PRIMARY KEY CLUSTERED ([id])
);

-- CreateTable
CREATE TABLE [dbo].[areas] (
    [id] NVARCHAR(1000) NOT NULL,
    [nombre] NVARCHAR(1000) NOT NULL,
    [approverId] NVARCHAR(1000),
    [allowedPrefixes] NVARCHAR(1000) NOT NULL CONSTRAINT [areas_allowedPrefixes_df] DEFAULT '[]',
    [allowedIds] NVARCHAR(1000) NOT NULL CONSTRAINT [areas_allowedIds_df] DEFAULT '[]',
    CONSTRAINT [areas_pkey] PRIMARY KEY CLUSTERED ([id])
);

-- CreateTable
CREATE TABLE [dbo].[partidas_contables] (
    [codigo] NVARCHAR(1000) NOT NULL,
    [descripcion] NVARCHAR(1000) NOT NULL CONSTRAINT [partidas_contables_descripcion_df] DEFAULT '',
    CONSTRAINT [partidas_contables_pkey] PRIMARY KEY CLUSTERED ([codigo])
);

-- CreateTable
CREATE TABLE [dbo].[movilidad_partidas] (
    [codigo] NVARCHAR(1000) NOT NULL,
    CONSTRAINT [movilidad_partidas_pkey] PRIMARY KEY CLUSTERED ([codigo])
);

-- CreateTable
CREATE TABLE [dbo].[counters] (
    [dni] NVARCHAR(1000) NOT NULL,
    [count] INT NOT NULL CONSTRAINT [counters_count_df] DEFAULT 0,
    CONSTRAINT [counters_pkey] PRIMARY KEY CLUSTERED ([dni])
);

-- CreateTable
CREATE TABLE [dbo].[planillas] (
    [id] NVARCHAR(1000) NOT NULL,
    [serie] NVARCHAR(1000) NOT NULL,
    [numero] NVARCHAR(1000) NOT NULL,
    [fechaEmision] DATE NOT NULL,
    [fechaRegistro] DATETIME2 NOT NULL CONSTRAINT [planillas_fechaRegistro_df] DEFAULT CURRENT_TIMESTAMP,
    [userId] NVARCHAR(1000) NOT NULL,
    [userDni] NVARCHAR(1000) NOT NULL,
    [userNombre] NVARCHAR(1000) NOT NULL,
    [areaId] NVARCHAR(1000) NOT NULL CONSTRAINT [planillas_areaId_df] DEFAULT '',
    [areaNombre] NVARCHAR(1000) NOT NULL CONSTRAINT [planillas_areaNombre_df] DEFAULT '',
    [vbOk] BIT NOT NULL CONSTRAINT [planillas_vbOk_df] DEFAULT 0,
    [vbById] NVARCHAR(1000),
    [vbByName] NVARCHAR(1000),
    [vbAt] DATETIME2,
    [pagado] BIT NOT NULL CONSTRAINT [planillas_pagado_df] DEFAULT 0,
    [pagadoById] NVARCHAR(1000),
    [pagadoByName] NVARCHAR(1000),
    [pagadoAt] DATETIME2,
    [pdfPath] NVARCHAR(1000) NOT NULL,
    CONSTRAINT [planillas_pkey] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [planillas_userDni_serie_numero_key] UNIQUE NONCLUSTERED ([userDni], [serie], [numero])
);

-- CreateTable
CREATE TABLE [dbo].[planilla_lineas] (
    [id] NVARCHAR(1000) NOT NULL,
    [planillaId] NVARCHAR(1000) NOT NULL,
    [orden] INT NOT NULL,
    [destino] NVARCHAR(1000) NOT NULL,
    [motivo] NVARCHAR(1000) NOT NULL,
    [proyecto] NVARCHAR(1000) NOT NULL,
    [pc] NVARCHAR(1000) NOT NULL,
    [monto] DECIMAL(12,2) NOT NULL,
    CONSTRAINT [planilla_lineas_pkey] PRIMARY KEY CLUSTERED ([id])
);

-- CreateTable
CREATE TABLE [dbo].[comprobantes] (
    [id] NVARCHAR(1000) NOT NULL,
    [planillaId] NVARCHAR(1000) NOT NULL,
    [originalName] NVARCHAR(1000) NOT NULL,
    [storagePath] NVARCHAR(1000) NOT NULL,
    [uploadedById] NVARCHAR(1000) NOT NULL,
    [uploadedByName] NVARCHAR(1000) NOT NULL,
    [uploadedAt] DATETIME2 NOT NULL CONSTRAINT [comprobantes_uploadedAt_df] DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT [comprobantes_pkey] PRIMARY KEY CLUSTERED ([id])
);

-- CreateIndex
CREATE NONCLUSTERED INDEX [refresh_tokens_userId_idx] ON [dbo].[refresh_tokens]([userId]);

-- CreateIndex
CREATE NONCLUSTERED INDEX [planillas_userId_idx] ON [dbo].[planillas]([userId]);

-- CreateIndex
CREATE NONCLUSTERED INDEX [planillas_areaId_idx] ON [dbo].[planillas]([areaId]);

-- CreateIndex
CREATE NONCLUSTERED INDEX [planillas_fechaEmision_idx] ON [dbo].[planillas]([fechaEmision]);

-- CreateIndex
CREATE NONCLUSTERED INDEX [planilla_lineas_planillaId_idx] ON [dbo].[planilla_lineas]([planillaId]);

-- CreateIndex
CREATE NONCLUSTERED INDEX [comprobantes_planillaId_idx] ON [dbo].[comprobantes]([planillaId]);

-- AddForeignKey
ALTER TABLE [dbo].[users] ADD CONSTRAINT [users_empresaId_fkey] FOREIGN KEY ([empresaId]) REFERENCES [dbo].[empresas]([id]) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE [dbo].[users] ADD CONSTRAINT [users_areaId_fkey] FOREIGN KEY ([areaId]) REFERENCES [dbo].[areas]([id]) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE [dbo].[refresh_tokens] ADD CONSTRAINT [refresh_tokens_userId_fkey] FOREIGN KEY ([userId]) REFERENCES [dbo].[users]([id]) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE [dbo].[areas] ADD CONSTRAINT [areas_approverId_fkey] FOREIGN KEY ([approverId]) REFERENCES [dbo].[users]([id]) ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE [dbo].[planillas] ADD CONSTRAINT [planillas_userId_fkey] FOREIGN KEY ([userId]) REFERENCES [dbo].[users]([id]) ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE [dbo].[planilla_lineas] ADD CONSTRAINT [planilla_lineas_planillaId_fkey] FOREIGN KEY ([planillaId]) REFERENCES [dbo].[planillas]([id]) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE [dbo].[comprobantes] ADD CONSTRAINT [comprobantes_planillaId_fkey] FOREIGN KEY ([planillaId]) REFERENCES [dbo].[planillas]([id]) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE [dbo].[comprobantes] ADD CONSTRAINT [comprobantes_uploadedById_fkey] FOREIGN KEY ([uploadedById]) REFERENCES [dbo].[users]([id]) ON DELETE NO ACTION ON UPDATE NO ACTION;

COMMIT TRAN;

END TRY
BEGIN CATCH

IF @@TRANCOUNT > 0
BEGIN
    ROLLBACK TRAN;
END;
THROW

END CATCH
