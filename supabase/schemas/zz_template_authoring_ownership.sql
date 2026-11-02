grant create on schema sheet_composition to sheet_api;
alter function sheet_composition.template_catalog(uuid) owner to sheet_api;
alter function sheet_composition.template_preview(uuid) owner to sheet_api;
alter function sheet_composition.template_authoring(text,uuid,uuid,uuid,uuid,jsonb,uuid) owner to sheet_api;
alter function sheet_composition.create_template(text,text,uuid) owner to sheet_api;
alter function sheet_composition.publish_template_revision(uuid,uuid,uuid) owner to sheet_api;
revoke create on schema sheet_composition from sheet_api;
