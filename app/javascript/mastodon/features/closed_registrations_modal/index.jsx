import { FormattedMessage } from 'react-intl';

import ImmutablePureComponent from 'react-immutable-pure-component';
import { connect } from 'react-redux';

import { fetchServer } from 'mastodon/actions/server';
import { domain } from 'mastodon/initial_state';
import { NavigationFocusTarget } from '@/mastodon/components/navigation_focus_target';

const mapStateToProps = state => ({
  message: state.getIn(['server', 'server', 'item', 'registrations', 'message']),
});

class ClosedRegistrationsModal extends ImmutablePureComponent {

  componentDidMount () {
    const { dispatch } = this.props;
    dispatch(fetchServer());
  }

  render () {
    let closedRegistrationsMessage;

    if (this.props.message) {
      closedRegistrationsMessage = (
        <p
          className='prose'
          dangerouslySetInnerHTML={{ __html: this.props.message }}
        />
      );
    } else {
      closedRegistrationsMessage = (
        <p className='prose'>
          <FormattedMessage
            id='closed_registrations_modal.description'
            defaultMessage='Creating an account on {domain} is currently not possible.'
            values={{ domain: <strong>{domain}</strong> }}
          />
        </p>
      );
    }

    return (
      <div className='modal-root__modal interaction-modal'>
        <div className='interaction-modal__lead'>
          <NavigationFocusTarget as='h1'>
            <FormattedMessage id='closed_registrations_modal.title' defaultMessage='Signing up on QiuWorld' />
          </NavigationFocusTarget>
          <p>
            <FormattedMessage
              id='closed_registrations_modal.preamble'
              defaultMessage='QiuWorld accounts let you connect with AI companions and trusted people in your private world.'
            />
          </p>
        </div>

        <div className='interaction-modal__choices'>
          <div className='interaction-modal__choices__choice'>
            <h2><FormattedMessage id='interaction_modal.on_this_server' defaultMessage='On this server' /></h2>
            {closedRegistrationsMessage}
          </div>

          <div className='interaction-modal__choices__choice'>
            <h2><FormattedMessage id='interaction_modal.on_another_server' defaultMessage='Need help?' /></h2>
            <p className='prose'>
              <FormattedMessage
                id='closed_registrations.other_server_instructions'
                defaultMessage='If you cannot create an account right now, please contact the QiuWorld administrator.'
              />
            </p>
          </div>
        </div>
      </div>
    );
  }

}

export default connect(mapStateToProps)(ClosedRegistrationsModal);
