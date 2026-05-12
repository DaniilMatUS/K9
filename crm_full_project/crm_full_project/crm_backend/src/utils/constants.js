const ROLE = {
  ADMIN: 'admin',
  MANAGER: 'manager',
};

const CLIENT_STATUS = {
  LEAD: 'lead',
  CONTACT_ESTABLISHED: 'contact_established',
  NEGOTIATION: 'negotiation',
  CONTRACT: 'contract',
  CUSTOMER: 'customer',
  LOST: 'lost',
};

const CLIENT_SOURCE = {
  WEBSITE: 'website',
  RECOMMENDATION: 'recommendation',
  COLD_CALL: 'cold_call',
  SOCIAL_NETWORKS: 'social_networks',
  OTHER: 'other',
};

module.exports = { ROLE, CLIENT_STATUS, CLIENT_SOURCE };
